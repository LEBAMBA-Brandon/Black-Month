<?php

namespace App\Services\Tickets;

use App\Models\Ticket;
use App\Models\User;
use chillerlan\QRCode\Output\QRGdImagePNG;
use chillerlan\QRCode\QRCode;
use chillerlan\QRCode\QROptions;

/** Émission des billets et génération de l'image du QR (F-10, F-11). */
final class TicketService
{
    public function __construct(private readonly TicketSigner $signer) {}

    /** Billet actif de l'utilisateur, créé s'il n'existe pas (dans la transaction de la place). */
    public function issue(User $user, int $seatNumber): Ticket
    {
        /** @var Ticket|null $existing */
        $existing = Ticket::query()->where('user_id', $user->id)->where('status', '<>', 'revoked')->first();
        if ($existing !== null) {
            return $existing;
        }

        return Ticket::query()->create([
            'user_id' => $user->id,
            'number' => self::number($seatNumber),
            'status' => Ticket::STATUS_ACTIVE,
            'issued_at' => now(),
        ]);
    }

    /** Place 42 -> BM-0042 (numéro lisible pour la saisie manuelle). */
    public static function number(int $seatNumber): string
    {
        return sprintf('BM-%04d', $seatNumber);
    }

    public function qrPayload(Ticket $ticket): string
    {
        return $this->signer->payload($ticket->id);
    }

    /** Image PNG du QR, pour l'email (intégrée + pièce jointe). */
    public function qrPng(Ticket $ticket): string
    {
        $options = new QROptions([
            'outputInterface' => QRGdImagePNG::class,
            'outputBase64' => false,
            'scale' => 10,
            'quietzoneSize' => 4,
        ]);

        return (new QRCode($options))->render($this->qrPayload($ticket));
    }
}
