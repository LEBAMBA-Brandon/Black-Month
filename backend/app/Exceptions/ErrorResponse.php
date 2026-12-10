<?php

namespace App\Exceptions;

use Illuminate\Http\JsonResponse;

/** Construit le corps d'erreur unique de l'API (section 8.1). */
final class ErrorResponse
{
    /**
     * @param  array<string, string>  $fields
     * @param  array<string, string>  $headers
     */
    public static function make(int $status, string $code, string $message, array $fields = [], array $headers = []): JsonResponse
    {
        return new JsonResponse(
            ['error' => ['code' => $code, 'message' => $message, 'fields' => (object) $fields]],
            $status,
            $headers,
            JSON_UNESCAPED_UNICODE,
        );
    }
}
