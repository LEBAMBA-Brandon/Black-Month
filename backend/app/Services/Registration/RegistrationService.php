<?php

namespace App\Services\Registration;

use App\Exceptions\ApiException;
use App\Models\EmailVerification;
use App\Models\EventSetting;
use App\Models\User;
use App\Services\Auth\TurnstileVerifier;
use App\Services\Event\SeatAllocator;
use App\Services\Mail\Outbox;
use App\Services\Tickets\TicketService;
use App\Support\EmailCipher;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;

/**
 * Parcours d'inscription (sections 3, 4.1 et 5.1).
 *
 * Note pédagogique : en Laravel « classique », cette logique finirait dans
 * le contrôleur. On l'isole dans un service (comme un Notifier côté
 * Flutter) : le contrôleur ne fait que traduire HTTP <-> service, et les
 * règles critiques se testent sans passer par HTTP.
 */
final class RegistrationService
{
    public const NEUTRAL_MESSAGE = 'If this account exists, an email has been sent.';

    public const NEUTRAL_RESEND_MESSAGE = 'If this account exists, a new code has been sent.';

    public function __construct(
        private readonly EmailCipher $cipher,
        private readonly TurnstileVerifier $turnstile,
        private readonly SeatAllocator $seats,
        private readonly TicketService $tickets,
        private readonly Outbox $outbox,
    ) {}

    /**
     * Crée un compte « pending » et met un code en file. Toujours la même
     * réponse, que l'email soit nouveau ou déjà inscrit (F-09).
     *
     * @param  array{first_name: string, last_name: string, email: string, password: string, phone?: string|null, organization?: string|null, age_group: string, parental_consent?: bool, terms_version: string, turnstile_token: string}  $data
     */
    public function register(array $data, ?string $ip): int
    {
        if (! EventSetting::current()->registration_open) {
            throw ApiException::registrationClosed();
        }
        if (! $this->turnstile->passes($data['turnstile_token'], $ip)) {
            throw ApiException::turnstileFailed();
        }

        $email = EmailCipher::normalize($data['email']);
        $hash = $this->cipher->hash($email);

        /** @var User|null $existing */
        $existing = User::query()->where('email_hash', $hash)->first();
        if ($existing !== null) {
            // Compte déjà connu : on ne modifie RIEN (sinon un tiers pourrait
            // remplacer le mot de passe d'une inscription en cours). On
            // renvoie seulement un code s'il est toujours en attente.
            if ($existing->status === User::STATUS_PENDING && $this->takeResendSlot($hash) === null) {
                $this->issueCode($existing);
            }

            return $this->cooldown();
        }

        try {
            DB::transaction(function () use ($data, $email, $hash): void {
                $phone = $data['phone'] ?? null;
                $user = User::query()->create([
                    'email_encrypted' => $this->cipher->encrypt($email),
                    'email_hash' => $hash,
                    'email_masked' => EmailCipher::mask($email),
                    'password_hash' => Hash::make($data['password']),
                    'first_name' => $data['first_name'],
                    'last_name' => $data['last_name'],
                    'phone_encrypted' => $phone === null || $phone === '' ? null : $this->cipher->encrypt($phone),
                    'organization' => $data['organization'] ?? null,
                    'age_group' => $data['age_group'],
                    'parental_consent' => $data['age_group'] === 'under_18' && ($data['parental_consent'] ?? false),
                    'terms_version' => $data['terms_version'],
                    'terms_accepted_at' => now(),
                    'status' => User::STATUS_PENDING,
                ]);
                $this->takeResendSlot($hash);
                $this->issueCode($user);
            });
        } catch (UniqueConstraintViolationException) {
            // Deux envois simultanés du même email : le premier a gagné.
        }

        return $this->cooldown();
    }

    /** Renvoie un code (60 s entre deux envois, 5 par heure). Réponse neutre. */
    public function resendCode(string $email): int
    {
        $hash = $this->cipher->hash($email);
        $wait = $this->takeResendSlot($hash);
        if ($wait !== null) {
            // Limite appliquée même aux emails inconnus : le 429 ne révèle rien.
            throw ApiException::rateLimited($wait);
        }

        /** @var User|null $user */
        $user = User::query()->where('email_hash', $hash)->first();
        if ($user !== null && $user->status === User::STATUS_PENDING) {
            $this->issueCode($user);
        }

        return $this->cooldown();
    }

    /** Vérifie le code ; s'il est bon, attribue la place dans la même transaction. */
    public function verify(string $email, string $code, bool $joinWaitlist): VerificationResult
    {
        /** @var User|null $user */
        $user = User::query()->where('email_hash', $this->cipher->hash($email))->first();
        if ($user === null || $user->status !== User::STATUS_PENDING) {
            throw ApiException::notFound(__('No pending registration for this address.'));
        }

        $this->checkCode($user, $code);

        return DB::transaction(function () use ($user, $joinWaitlist): VerificationResult {
            /** @var EmailVerification|null $verification */
            $verification = EmailVerification::query()->where('user_id', $user->id)->lockForUpdate()->first();
            $user->refresh();
            if ($verification === null || $verification->consumed_at !== null || $user->status !== User::STATUS_PENDING) {
                // Double envoi : la première requête a déjà tout traité.
                throw ApiException::notFound(__('No pending registration for this address.'));
            }

            $seat = $this->seats->allocate($user);
            if ($seat === null) {
                if (! $joinWaitlist) {
                    // Rollback : le code n'est PAS consommé, le front propose
                    // la liste d'attente et renvoie le même code.
                    throw ApiException::seatsFull();
                }
                $verification->forceFill(['consumed_at' => now()])->save();
                $user->forceFill(['status' => User::STATUS_WAITLISTED, 'verified_at' => now()])->save();
                DB::statement('INSERT INTO waitlist (user_id) VALUES (?) ON CONFLICT DO NOTHING', [$user->id]);

                return VerificationResult::waitlisted($user, $this->waitlistRank($user));
            }

            $verification->forceFill(['consumed_at' => now()])->save();
            $user->forceFill(['status' => User::STATUS_VERIFIED, 'verified_at' => now()])->save();
            $ticket = $this->tickets->issue($user, $seat);
            $this->outbox->queueTicket($user, $ticket->id);

            return VerificationResult::verified($user);
        });
    }

    /** Supprime les comptes jamais vérifiés après 24 h (F-04). */
    public function purgeExpiredPending(): int
    {
        $hours = (int) config('blackmonth.registration.pending_ttl_hours');

        return User::query()
            ->where('status', User::STATUS_PENDING)
            ->where('created_at', '<', now()->subHours($hours))
            ->delete();
    }

    /** Contrôle du code : 10 min, 5 essais, puis 15 min de blocage. */
    private function checkCode(User $user, string $code): void
    {
        $outcome = DB::transaction(function () use ($user, $code): ?int {
            /** @var EmailVerification|null $verification */
            $verification = EmailVerification::query()->where('user_id', $user->id)->lockForUpdate()->first();
            if ($verification === null || $verification->consumed_at !== null) {
                throw ApiException::notFound(__('No pending registration for this address.'));
            }
            if ($verification->locked_until !== null && $verification->locked_until->isFuture()) {
                throw ApiException::rateLimited((int) ceil(now()->diffInSeconds($verification->locked_until)));
            }
            $max = (int) config('blackmonth.registration.code_max_attempts');
            if ($verification->expires_at->isPast() || $verification->attempts >= $max) {
                throw ApiException::otpExpired();
            }
            if (hash_equals($verification->code_hash, $this->hashCode($user, $code))) {
                return null;
            }

            $attempts = $verification->attempts + 1;
            $verification->forceFill([
                'attempts' => $attempts,
                'locked_until' => $attempts >= $max
                    ? now()->addMinutes((int) config('blackmonth.registration.lockout_minutes'))
                    : null,
            ])->save();

            return $max - $attempts;   // essais restants (le compteur est enregistré)
        });

        if ($outcome === null) {
            return;
        }
        if ($outcome <= 0) {
            throw ApiException::rateLimited((int) config('blackmonth.registration.lockout_minutes') * 60);
        }
        $message = $outcome > 1
            ? __('Incorrect code. You have :count attempts left.', ['count' => $outcome])
            : __('Incorrect code. You have :count attempt left.', ['count' => $outcome]);

        throw ApiException::validation(['code' => $message], __('Incorrect code.'));
    }

    private function issueCode(User $user): void
    {
        $code = sprintf('%06d', random_int(0, 999_999));
        EmailVerification::query()->updateOrCreate(['user_id' => $user->id], [
            'code_hash' => $this->hashCode($user, $code),
            'attempts' => 0,
            'expires_at' => now()->addMinutes((int) config('blackmonth.registration.code_ttl_minutes')),
            'locked_until' => null,
            'consumed_at' => null,
            'created_at' => now(),
        ]);
        $this->outbox->queueCode($user, $code);
    }

    private function hashCode(User $user, string $code): string
    {
        return hash_hmac('sha256', $user->id.'|'.trim($code), (string) config('app.key'));
    }

    /**
     * Réserve un envoi de code pour cet email. Renvoie null si c'est permis,
     * sinon le nombre de secondes à attendre.
     */
    private function takeResendSlot(string $emailHash): ?int
    {
        $cooldownKey = 'code-cooldown:'.$emailHash;
        $hourKey = 'code-hour:'.$emailHash;
        $perHour = (int) config('blackmonth.registration.resend_per_hour');

        if (RateLimiter::tooManyAttempts($cooldownKey, 1)) {
            return RateLimiter::availableIn($cooldownKey);
        }
        if (RateLimiter::tooManyAttempts($hourKey, $perHour)) {
            return RateLimiter::availableIn($hourKey);
        }
        RateLimiter::hit($cooldownKey, $this->cooldown());
        RateLimiter::hit($hourKey, 3600);

        return null;
    }

    private function cooldown(): int
    {
        return (int) config('blackmonth.registration.resend_cooldown_seconds');
    }

    private function waitlistRank(User $user): int
    {
        $row = DB::selectOne(
            'SELECT count(*) AS rank FROM waitlist WHERE position <= (SELECT position FROM waitlist WHERE user_id = ?)',
            [$user->id],
        );

        return (int) ($row->rank ?? 0);
    }
}
