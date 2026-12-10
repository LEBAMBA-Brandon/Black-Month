<?php

namespace App\Mail;

use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Attachment;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;

/** Confirmation d'inscription avec le billet QR (F-10). */
class TicketMail extends Mailable
{
    public function __construct(
        public readonly string $firstName,
        public readonly string $ticketNumber,
        public readonly string $eventName,
        public readonly string $venue,
        public readonly string $dateLabel,
        public readonly string $qrPng,
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(subject: "Votre billet {$this->ticketNumber} – {$this->eventName}");
    }

    public function content(): Content
    {
        return new Content(view: 'mail.ticket', text: 'mail.ticket-text');
    }

    /** @return array<int, Attachment> */
    public function attachments(): array
    {
        return [
            Attachment::fromData(fn (): string => $this->qrPng, "billet-{$this->ticketNumber}.png")->withMime('image/png'),
        ];
    }
}
