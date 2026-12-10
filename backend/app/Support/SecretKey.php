<?php

namespace App\Support;

use RuntimeException;

/** Lit une clé du .env au format « base64:... » (générée par blackmonth:keys). */
final class SecretKey
{
    public static function decode(?string $value, string $name, int $minBytes = 32): string
    {
        $raw = is_string($value) && str_starts_with($value, 'base64:')
            ? base64_decode(substr($value, 7), true)
            : $value;
        if (! is_string($raw) || strlen($raw) < $minBytes) {
            throw new RuntimeException("Clé {$name} absente ou trop courte : lancez php artisan blackmonth:keys.");
        }

        return $raw;
    }
}
