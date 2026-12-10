<?php

namespace App\Mail;

use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;

/** Code à 6 chiffres (F-03). */
class VerificationCodeMail extends Mailable
{
    public function __construct(
        public readonly string $firstName,
        public readonly string $code,
        public readonly int $validMinutes,
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(subject: "Votre code Black Month Science : {$this->code}");
    }

    public function content(): Content
    {
        return new Content(view: 'mail.verification-code', text: 'mail.verification-code-text');
    }
}
