<?php

namespace App\Services\Mail;

use App\Models\EmailOutbox;
use App\Models\User;
use Illuminate\Support\Facades\Crypt;

/**
 * Met un email en file (table email_outbox). L'envoi réel est fait par
 * « php artisan outbox:send », hors du chemin des requêtes.
 *
 * Le code de vérification est chiffré dans la file (Crypt, clé APP_KEY) et
 * effacé après envoi : il n'est jamais stocké en clair.
 */
final class Outbox
{
    public function queueCode(User $user, string $code): void
    {
        EmailOutbox::query()->create([
            'user_id' => $user->id,
            'template' => EmailOutbox::TEMPLATE_OTP,
            'payload' => ['code' => Crypt::encryptString($code)],
            'next_try_at' => now(),
        ]);
    }

    public function queueTicket(User $user, string $ticketId): void
    {
        EmailOutbox::query()->create([
            'user_id' => $user->id,
            'template' => EmailOutbox::TEMPLATE_TICKET,
            'payload' => ['ticket_id' => $ticketId],
            'next_try_at' => now(),
        ]);
    }
}
