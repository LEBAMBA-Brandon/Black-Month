<?php

namespace App\Services\Tickets;

use App\Support\Base64Url;

/**
 * Contenu du QR des billets (section 5.2) : BM1.<ticket_id>.<signature>,
 * signature = HMAC-SHA256 tronqué à 16 octets, encodé en base64url.
 * Jamais d'email ni d'identifiant en base autre que l'UUID aléatoire.
 */
final class TicketSigner
{
    public function __construct(private readonly string $key) {}

    public function payload(string $ticketId): string
    {
        return 'BM1.'.$ticketId.'.'.$this->signature($ticketId);
    }

    /** Identifiant du billet si la signature est valide, sinon null. */
    public function verify(string $payload): ?string
    {
        $parts = explode('.', trim($payload));
        if (count($parts) !== 3 || $parts[0] !== 'BM1') {
            return null;
        }

        return hash_equals($this->signature($parts[1]), $parts[2]) ? $parts[1] : null;
    }

    private function signature(string $ticketId): string
    {
        return Base64Url::encode(substr(hash_hmac('sha256', $ticketId, $this->key, true), 0, 16));
    }
}
