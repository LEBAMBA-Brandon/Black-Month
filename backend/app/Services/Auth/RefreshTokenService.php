<?php

namespace App\Services\Auth;

use App\Exceptions\ApiException;
use App\Models\RefreshToken;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Symfony\Component\HttpFoundation\Cookie;

/**
 * Jetons de rafraîchissement : cookie HttpOnly; Secure; SameSite=Strict;
 * Path=/api/v1/auth, rotation à chaque usage, révocation de toute la
 * famille si un jeton déjà utilisé revient (vol probable).
 *
 * Note pédagogique : Laravel Sanctum gère des jetons « longue durée » sans
 * rotation. Le cahier demande une rotation avec détection de réutilisation :
 * on le code ici en ~80 lignes plutôt que d'adapter Sanctum.
 */
final class RefreshTokenService
{
    public function __construct(
        private readonly string $cookieName,
        private readonly string $cookiePath,
        private readonly int $ttlDays,
        private readonly bool $secure,
    ) {}

    public function cookieName(): string
    {
        return $this->cookieName;
    }

    /** Nouveau jeton (nouvelle famille si $familyId est null). Renvoie le cookie. */
    public function issue(User $user, ?string $familyId = null): Cookie
    {
        $plain = Str::random(64);
        RefreshToken::query()->create([
            'user_id' => $user->id,
            'family_id' => $familyId ?? (string) Str::uuid(),
            'token_hash' => hash('sha256', $plain),
            'expires_at' => now()->addDays($this->ttlDays),
        ]);

        return $this->cookie($plain, $this->ttlDays * 24 * 60);
    }

    /**
     * Échange un jeton contre un nouveau. Renvoie l'utilisateur et le cookie.
     *
     * @return array{0: User, 1: Cookie}
     */
    public function rotate(?string $plain): array
    {
        if ($plain === null || $plain === '') {
            throw ApiException::unauthenticated();
        }

        $result = DB::transaction(function () use ($plain): array|string {
            /** @var RefreshToken|null $token */
            $token = RefreshToken::query()
                ->where('token_hash', hash('sha256', $plain))
                ->lockForUpdate()
                ->first();

            if ($token === null || $token->revoked_at !== null || $token->expires_at->isPast()) {
                return 'invalid';
            }
            if ($token->used_at !== null) {
                // Réutilisation d'un ancien jeton : on coupe toute la famille.
                $this->revokeFamily($token->family_id);

                return 'reused';
            }

            $user = User::query()->find($token->user_id);
            if ($user === null || $user->status === User::STATUS_DISABLED) {
                return 'invalid';
            }
            $token->forceFill(['used_at' => now()])->save();

            return [$user, $this->issue($user, $token->family_id)];
        });

        if (! is_array($result)) {
            throw ApiException::unauthenticated();
        }

        return $result;
    }

    public function revoke(?string $plain): void
    {
        if ($plain === null || $plain === '') {
            return;
        }
        $familyId = RefreshToken::query()->where('token_hash', hash('sha256', $plain))->value('family_id');
        if (is_string($familyId)) {
            $this->revokeFamily($familyId);
        }
    }

    public function revokeAllFor(User $user): void
    {
        RefreshToken::query()->where('user_id', $user->id)->whereNull('revoked_at')->update(['revoked_at' => now()]);
    }

    public function forgetCookie(): Cookie
    {
        return $this->cookie('', -60);
    }

    private function revokeFamily(string $familyId): void
    {
        RefreshToken::query()->where('family_id', $familyId)->whereNull('revoked_at')->update(['revoked_at' => now()]);
    }

    private function cookie(string $value, int $minutes): Cookie
    {
        return Cookie::create(
            name: $this->cookieName,
            value: $value,
            expire: $minutes > 0 ? now()->addMinutes($minutes) : 1,
            path: $this->cookiePath,
            secure: $this->secure,
            httpOnly: true,
            raw: true,
            sameSite: Cookie::SAMESITE_STRICT,
        );
    }
}
