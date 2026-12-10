<?php

namespace App\Services\Auth;

use App\Models\User;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Illuminate\Support\Str;
use Throwable;

/**
 * Jeton d'accès JWT HS256 de 15 minutes (section 10.2). Il ne contient
 * jamais l'email : seulement l'identifiant (aléatoire) et le rôle.
 */
final class JwtService
{
    public function __construct(
        private readonly string $secret,
        private readonly int $ttl,
        private readonly string $issuer,
    ) {}

    public function ttl(): int
    {
        return $this->ttl;
    }

    public function issue(User $user): string
    {
        $now = now()->getTimestamp();

        return JWT::encode([
            'iss' => $this->issuer,
            'sub' => $user->id,
            'role' => $user->role,
            'iat' => $now,
            'exp' => $now + $this->ttl,
            'jti' => (string) Str::uuid(),
        ], $this->secret, 'HS256');
    }

    /** Identifiant de l'utilisateur, ou null si le jeton est invalide ou expiré. */
    public function userId(string $token): ?string
    {
        try {
            JWT::$timestamp = now()->getTimestamp();
            $claims = JWT::decode($token, new Key($this->secret, 'HS256'));
        } catch (Throwable) {
            return null;
        } finally {
            JWT::$timestamp = null;
        }

        return isset($claims->sub) && is_string($claims->sub) && ($claims->iss ?? null) === $this->issuer
            ? $claims->sub
            : null;
    }
}
