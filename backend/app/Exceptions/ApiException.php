<?php

namespace App\Exceptions;

use Illuminate\Http\JsonResponse;
use RuntimeException;

/**
 * Erreur métier rendue au format unique de la section 8.1 :
 * { "error": { "code", "message", "fields" } }.
 *
 * Note pédagogique : c'est l'équivalent côté serveur de la sealed class
 * AppFailure du front ; chaque code ici correspond à une sous-classe là-bas.
 */
class ApiException extends RuntimeException
{
    /**
     * @param  array<string, string>  $fields
     * @param  array<string, string>  $headers
     */
    public function __construct(
        public readonly int $status,
        public readonly string $errorCode,
        string $message,
        public readonly array $fields = [],
        public readonly array $headers = [],
    ) {
        parent::__construct($message);
    }

    public static function seatsFull(): self
    {
        return new self(409, 'SEATS_FULL', __('All seats are taken. You can join the waiting list.'));
    }

    public static function turnstileFailed(): self
    {
        return new self(400, 'TURNSTILE_FAILED', __('The anti-bot check failed. Please try again.'));
    }

    public static function registrationClosed(): self
    {
        return new self(403, 'REGISTRATION_CLOSED', __('Registration is closed for now.'));
    }

    public static function otpExpired(): self
    {
        return new self(410, 'OTP_EXPIRED', __('This code has expired. Request a new one.'));
    }

    public static function notFound(?string $message = null): self
    {
        return new self(404, 'NOT_FOUND', $message ?? __('Resource not found.'));
    }

    public static function unauthenticated(?string $message = null): self
    {
        return new self(401, 'UNAUTHENTICATED', $message ?? __('Your session has expired. Please sign in again.'));
    }

    public static function forbidden(string $message): self
    {
        return new self(403, 'FORBIDDEN', $message);
    }

    public static function rateLimited(int $retryAfterSeconds): self
    {
        $seconds = max(1, $retryAfterSeconds);

        return new self(
            429,
            'RATE_LIMITED',
            __('Too many attempts. Try again in :seconds seconds.', ['seconds' => $seconds]),
            headers: ['Retry-After' => (string) $seconds],
        );
    }

    /** @param array<string, string> $fields */
    public static function validation(array $fields, ?string $message = null): self
    {
        return new self(422, 'VALIDATION_ERROR', $message ?? __('Some fields need to be corrected.'), $fields);
    }

    public function render(): JsonResponse
    {
        return ErrorResponse::make($this->status, $this->errorCode, $this->getMessage(), $this->fields, $this->headers);
    }
}
