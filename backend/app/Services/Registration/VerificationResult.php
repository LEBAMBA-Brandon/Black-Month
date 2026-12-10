<?php

namespace App\Services\Registration;

use App\Models\User;

/** Issue d'une vérification de code : place attribuée ou liste d'attente. */
final class VerificationResult
{
    private function __construct(
        public readonly string $status,
        public readonly User $user,
        public readonly ?int $waitlistPosition,
    ) {}

    public static function verified(User $user): self
    {
        return new self('verified', $user, null);
    }

    public static function waitlisted(User $user, int $position): self
    {
        return new self('waitlisted', $user, $position);
    }

    public function isVerified(): bool
    {
        return $this->status === 'verified';
    }
}
