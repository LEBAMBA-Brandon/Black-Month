<?php

namespace App\Services\Auth;

use App\Exceptions\ApiException;
use App\Models\User;
use App\Services\AuditLogger;
use App\Support\EmailCipher;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;

/**
 * Connexion (section 10.2 et 10.3) : 5 échecs par compte puis attente,
 * message neutre « Email ou mot de passe incorrect » (401) si l'email est
 * inconnu OU le mot de passe faux.
 */
final class LoginService
{
    /** Empreinte factice : même temps de calcul si l'email est inconnu. */
    private static ?string $dummyHash = null;

    public function __construct(
        private readonly EmailCipher $cipher,
        private readonly AuditLogger $audit,
    ) {}

    public function attempt(string $email, string $password, ?string $ip): User
    {
        $hash = $this->cipher->hash($email);
        $key = 'login-fail:'.$hash;
        $max = (int) config('blackmonth.login.failures_per_account');
        if (RateLimiter::tooManyAttempts($key, $max)) {
            throw ApiException::rateLimited(RateLimiter::availableIn($key));
        }

        /** @var User|null $user */
        $user = User::query()->where('email_hash', $hash)->first();
        $valid = Hash::check($password, $user?->password_hash ?? (self::$dummyHash ??= Hash::make(bin2hex(random_bytes(16)))));
        if ($user === null || ! $valid) {
            // Attente progressive : 15 min, remise à zéro après succès.
            RateLimiter::hit($key, 15 * 60);

            throw ApiException::unauthenticated(__('Incorrect email or password.'));
        }
        RateLimiter::clear($key);

        match ($user->status) {
            User::STATUS_PENDING => throw ApiException::forbidden(__('Your email address is not verified yet: enter the code you received by email ("I already have a code" button on the registration page).')),
            User::STATUS_WAITLISTED => throw ApiException::forbidden(__('You are on the waiting list. We will email you as soon as a seat opens up.')),
            User::STATUS_DISABLED => throw ApiException::forbidden(__('This account is disabled. Please contact the organisers.')),
            default => null,
        };

        if (Hash::needsRehash($user->password_hash)) {
            $user->forceFill(['password_hash' => Hash::make($password)])->save();
        }
        if ($user->isStaff()) {
            $this->audit->record('auth.staff_login', $user, $user->id, ['role' => $user->role], $ip);
        }

        return $user;
    }
}
