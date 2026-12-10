<?php

namespace App\Services\Mail;

use App\Mail\TicketMail;
use App\Mail\VerificationCodeMail;
use App\Models\EmailOutbox;
use App\Models\EventSetting;
use App\Models\Ticket;
use App\Models\User;
use App\Services\Tickets\TicketService;
use App\Support\EmailCipher;
use Illuminate\Mail\Mailable;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use RuntimeException;
use Throwable;

/**
 * Worker de la file email_outbox. Chaque email est verrouillé avec
 * SKIP LOCKED : plusieurs workers peuvent tourner sans double envoi.
 * L'email n'est déchiffré qu'ici, au moment de l'envoi (section 10.1).
 */
final class OutboxSender
{
    public function __construct(
        private readonly EmailCipher $cipher,
        private readonly TicketService $tickets,
    ) {}

    /** Envoie jusqu'à $limit emails. Renvoie [envoyés, échecs]. */
    public function process(int $limit): array
    {
        $sent = 0;
        $failed = 0;
        for ($i = 0; $i < $limit; $i++) {
            $outcome = DB::transaction(function (): ?bool {
                /** @var EmailOutbox|null $item */
                $item = EmailOutbox::query()
                    ->where('status', 'queued')
                    ->where('next_try_at', '<=', now())
                    ->orderBy('next_try_at')
                    ->lock('FOR UPDATE SKIP LOCKED')
                    ->first();
                if ($item === null) {
                    return null;
                }

                return $this->deliver($item);
            });
            if ($outcome === null) {
                break;
            }
            $outcome ? $sent++ : $failed++;
        }

        return [$sent, $failed];
    }

    private function deliver(EmailOutbox $item): bool
    {
        try {
            /** @var User|null $user */
            $user = $item->user_id === null ? null : User::query()->find($item->user_id);
            if ($user === null) {
                throw new RuntimeException('Destinataire supprimé.');
            }
            Mail::to($this->cipher->decrypt($user->email_encrypted))->send($this->mailable($item, $user));

            // Le code n'a plus de raison d'exister, même chiffré.
            $item->forceFill(['status' => 'sent', 'sent_at' => now(), 'payload' => [], 'last_error' => null])->save();

            return true;
        } catch (Throwable $e) {
            $attempts = $item->attempts + 1;
            $max = (int) config('blackmonth.outbox.max_attempts');
            $item->forceFill([
                'attempts' => $attempts,
                'status' => $attempts >= $max ? 'failed' : 'queued',
                // 2, 4, 8... minutes, plafonné à 1 h.
                'next_try_at' => now()->addMinutes(min(2 ** $attempts, 60)),
                'last_error' => mb_substr($e::class.': '.$e->getMessage(), 0, 500),
            ])->save();
            Log::warning('Envoi d\'email en échec', ['outbox_id' => $item->id, 'template' => $item->template, 'attempts' => $attempts]);

            return false;
        }
    }

    private function mailable(EmailOutbox $item, User $user): Mailable
    {
        return match ($item->template) {
            EmailOutbox::TEMPLATE_OTP => new VerificationCodeMail(
                $user->first_name,
                Crypt::decryptString((string) ($item->payload['code'] ?? '')),
                (int) config('blackmonth.registration.code_ttl_minutes'),
            ),
            EmailOutbox::TEMPLATE_TICKET => $this->ticketMail($item, $user),
            default => throw new RuntimeException("Modèle d'email inconnu : {$item->template}"),
        };
    }

    private function ticketMail(EmailOutbox $item, User $user): TicketMail
    {
        /** @var Ticket $ticket */
        $ticket = Ticket::query()->findOrFail((string) ($item->payload['ticket_id'] ?? ''));
        $event = EventSetting::current();

        return new TicketMail(
            $user->first_name,
            $ticket->number,
            $event->name,
            $event->venue,
            $event->opens_at->setTimezone('Africa/Libreville')->locale('fr')->isoFormat('dddd D MMMM YYYY [à] HH[h]mm'),
            $this->tickets->qrPng($ticket),
        );
    }
}
