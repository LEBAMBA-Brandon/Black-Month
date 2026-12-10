<?php

namespace App\Services\Auth;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Vérifie le jeton Cloudflare Turnstile côté serveur (F-08).
 * https://developers.cloudflare.com/turnstile/get-started/server-side-validation/
 */
final class TurnstileVerifier
{
    public function __construct(
        private readonly string $secret,
        private readonly string $verifyUrl,
    ) {}

    public function passes(?string $token, ?string $ip): bool
    {
        if ($token === null || $token === '' || strlen($token) > 2048) {
            return false;
        }
        try {
            $response = Http::asForm()->timeout(5)->post($this->verifyUrl, array_filter([
                'secret' => $this->secret,
                'response' => $token,
                'remoteip' => $ip,
            ]));

            return $response->ok() && $response->json('success') === true;
        } catch (Throwable $e) {
            // Cloudflare injoignable : on refuse (le formulaire peut réessayer).
            Log::warning('Turnstile injoignable', ['error' => $e->getMessage()]);

            return false;
        }
    }
}
