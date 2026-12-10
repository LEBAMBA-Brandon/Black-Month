<?php

namespace Tests\Feature\Auth;

use Tests\TestCase;

class ResendCodeTest extends TestCase
{
    public function test_renvoi_bloque_60_secondes_puis_nouveau_code(): void
    {
        $this->register()->assertStatus(202);
        $oldCode = $this->latestCode();

        $tooSoon = $this->postJson('/api/v1/auth/resend-code', ['email' => self::EMAIL]);
        $this->assertApiError($tooSoon, 429, 'RATE_LIMITED');
        $this->assertNotNull($tooSoon->headers->get('Retry-After'));

        $this->travel(61)->seconds();
        $this->postJson('/api/v1/auth/resend-code', ['email' => self::EMAIL])
            ->assertStatus(202)
            ->assertJsonPath('message', 'Si ce compte existe, un nouveau code a été envoyé.');

        $newCode = $this->latestCode();
        if ($newCode !== $oldCode) {
            // L'ancien code ne fonctionne plus.
            $this->assertApiError($this->verify($oldCode), 422, 'VALIDATION_ERROR');
        }
        $this->verify($newCode)->assertOk();
    }

    public function test_reponse_neutre_pour_un_email_inconnu(): void
    {
        $this->postJson('/api/v1/auth/resend-code', ['email' => 'inconnu@example.com'])
            ->assertStatus(202)
            ->assertJsonPath('message', 'Si ce compte existe, un nouveau code a été envoyé.');

        // Même limite qu'un vrai compte : le 429 ne révèle rien.
        $this->assertApiError($this->postJson('/api/v1/auth/resend-code', ['email' => 'inconnu@example.com']), 429, 'RATE_LIMITED');
    }

    public function test_cinq_envois_par_heure_au_maximum(): void
    {
        $this->register()->assertStatus(202);           // 1er envoi
        for ($i = 0; $i < 4; $i++) {                     // 2e à 5e
            $this->travel(61)->seconds();
            $this->postJson('/api/v1/auth/resend-code', ['email' => self::EMAIL])->assertStatus(202);
        }

        $this->travel(61)->seconds();
        $this->assertApiError($this->postJson('/api/v1/auth/resend-code', ['email' => self::EMAIL]), 429, 'RATE_LIMITED');
    }
}
