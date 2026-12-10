<?php

namespace Tests\Feature;

use Tests\TestCase;

/** Plateforme bilingue : anglais par défaut, français sur demande. */
class LocaleTest extends TestCase
{
    public function test_messages_are_in_english_by_default(): void
    {
        $response = $this->withHeader('Accept-Language', '')->postJson('/api/v1/auth/login', []);

        $this->assertApiError($response, 422, 'VALIDATION_ERROR');
        $this->assertSame('The email address is required.', $response->json('error.fields.email'));
        $response->assertHeader('Content-Language', 'en');
    }

    public function test_messages_are_in_french_when_asked(): void
    {
        $response = $this->withHeader('Accept-Language', 'fr-FR,fr;q=0.9')->postJson('/api/v1/auth/login', []);

        $this->assertSame("L'adresse email est obligatoire.", $response->json('error.fields.email'));
        $response->assertHeader('Content-Language', 'fr');
    }
}
