<?php

/*
|--------------------------------------------------------------------------
| Réglages métier et sécurité de Black Month Science
|--------------------------------------------------------------------------
| Toutes les clés secrètes viennent du fichier .env (jamais du dépôt Git) et
| doivent être différentes entre la recette et la production (section 10.4).
| Générer une clé : php artisan blackmonth:keys
*/

return [

    'crypto' => [
        // AES-256-GCM des emails et téléphones (section 10.1).
        'data_key' => env('BM_DATA_ENCRYPTION_KEY'),
        // HMAC-SHA256 de l'email normalisé : index aveugle (unicité, connexion).
        'email_hash_key' => env('BM_EMAIL_HASH_KEY'),
        // HMAC-SHA256 des billets (section 5.2). Ne quitte jamais le serveur.
        'ticket_key' => env('BM_TICKET_HMAC_KEY'),
    ],

    'jwt' => [
        'secret' => env('BM_JWT_SECRET'),
        'ttl' => (int) env('BM_JWT_TTL', 900),            // 15 minutes
        'issuer' => env('APP_URL', 'blackmonth'),
    ],

    'refresh' => [
        'cookie' => 'bm_refresh',
        'path' => '/api/v1/auth',
        'ttl_days' => (int) env('BM_REFRESH_TTL_DAYS', 14),
        // false uniquement en local sans HTTPS.
        'secure' => (bool) env('BM_REFRESH_COOKIE_SECURE', true),
    ],

    'turnstile' => [
        // Par défaut : clé secrète de TEST Cloudflare, qui valide toujours.
        'secret' => env('BM_TURNSTILE_SECRET') ?: '1x0000000000000000000000000000000AA',
        'verify_url' => 'https://challenges.cloudflare.com/turnstile/v0/siteverify',
    ],

    'registration' => [
        'terms_version' => env('BM_TERMS_VERSION', '2026-12-09-brouillon'),
        'code_ttl_minutes' => 10,       // F-03
        'code_max_attempts' => 5,       // F-03
        'lockout_minutes' => 15,        // section 10.2
        'resend_cooldown_seconds' => 60,
        'resend_per_hour' => 5,
        'pending_ttl_hours' => 24,      // F-04
        'register_per_ip_per_hour' => 5,
        'waitlist_offer_hours' => 48,   // F-07
    ],

    'login' => [
        'per_ip_per_15_min' => 10,
        'failures_per_account' => 5,
        'participant_password_min' => 10,
        'staff_password_min' => 14,
    ],

    // Valeurs initiales de la ligne event_settings (modifiables ensuite par
    // l'admin). Dates en ISO 8601 ; Libreville = UTC+1.
    'event' => [
        'name' => env('BM_EVENT_NAME', 'Black Month Science'),
        'venue' => env('BM_EVENT_VENUE', 'Libreville'),
        'capacity' => (int) env('BM_EVENT_CAPACITY', 300),
        'opens_at' => env('BM_EVENT_OPENS_AT', '2027-02-01T09:00:00+01:00'),
        'closes_at' => env('BM_EVENT_CLOSES_AT', '2027-02-28T18:00:00+01:00'),
    ],

    'outbox' => [
        'batch_size' => 50,
        'max_attempts' => 8,
    ],
];
