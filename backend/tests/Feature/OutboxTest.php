<?php

namespace Tests\Feature;

use App\Mail\TicketMail;
use App\Mail\VerificationCodeMail;
use App\Models\EmailOutbox;
use App\Models\User;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class OutboxTest extends TestCase
{
    public function test_le_worker_envoie_le_code_puis_l_efface(): void
    {
        Mail::fake();
        $this->register()->assertStatus(202);
        $code = $this->latestCode();

        $this->artisan('outbox:send')->assertSuccessful();

        Mail::assertSent(VerificationCodeMail::class, fn (VerificationCodeMail $mail) => $mail->hasTo(self::EMAIL) && $mail->code === $code);
        $item = EmailOutbox::query()->firstOrFail();
        $this->assertSame('sent', $item->status);
        $this->assertSame([], $item->payload, 'le code ne reste pas en base après envoi');
    }

    public function test_le_billet_part_avec_le_qr_en_piece_jointe(): void
    {
        Mail::fake();
        $this->registerAndVerify()->assertOk();

        $this->artisan('outbox:send')->assertSuccessful();

        $sent = Mail::sent(TicketMail::class, fn (TicketMail $mail) => $mail->hasTo(self::EMAIL));
        $this->assertCount(1, $sent);
        /** @var TicketMail $mail */
        $mail = $sent->first();
        $this->assertSame('BM-0001', $mail->ticketNumber);
        $this->assertStringStartsWith("\x89PNG", $mail->qrPng);
        $mail->assertHasAttachedData($mail->qrPng, 'billet-BM-0001.png', ['mime' => 'image/png']);
        $mail->assertSeeInHtml('BM-0001');
        $mail->assertDontSeeInHtml(self::EMAIL);
    }

    public function test_echec_d_envoi_reessaye_plus_tard(): void
    {
        $this->register()->assertStatus(202);
        User::query()->delete();   // destinataire disparu : l'envoi échoue proprement
        EmailOutbox::query()->create(['template' => 'otp', 'payload' => ['code' => 'x'], 'next_try_at' => now()]);

        $this->artisan('outbox:send')->assertSuccessful();

        $item = EmailOutbox::query()->firstOrFail();
        $this->assertSame('queued', $item->status);
        $this->assertSame(1, $item->attempts);
        $this->assertTrue($item->next_try_at->isFuture());
    }

    public function test_purge_des_comptes_non_verifies_apres_24_h(): void
    {
        $this->register('vieux@example.com')->assertStatus(202);
        $this->registerAndVerify('verifie@example.com')->assertOk();
        User::query()->update(['created_at' => now()->subHours(25)]);
        $this->register('recent@example.com')->assertStatus(202);

        $this->artisan('registrations:purge')->assertSuccessful();

        $this->assertNull($this->userByEmail('vieux@example.com'));
        $this->assertNotNull($this->userByEmail('verifie@example.com'));
        $this->assertNotNull($this->userByEmail('recent@example.com'));
    }
}
