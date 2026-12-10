<?php

namespace Tests\Feature\Auth;

use App\Models\AuditLog;
use App\Models\RefreshToken;
use App\Models\User;
use Illuminate\Testing\TestResponse;
use Symfony\Component\HttpFoundation\Cookie;
use Tests\TestCase;

class SessionTest extends TestCase
{
    private function refreshCookie(TestResponse $response): string
    {
        $cookie = collect($response->headers->getCookies())->first(fn (Cookie $c) => $c->getName() === 'bm_refresh');
        $this->assertNotNull($cookie, 'cookie de rafraîchissement attendu');

        return (string) $cookie->getValue();
    }

    private function login(string $password = self::PASSWORD, string $email = self::EMAIL): TestResponse
    {
        return $this->postJson('/api/v1/auth/login', ['email' => $email, 'password' => $password]);
    }

    private function refresh(string $cookie): TestResponse
    {
        return $this->withCredentials()->withUnencryptedCookie('bm_refresh', $cookie)->postJson('/api/v1/auth/refresh');
    }

    public function test_connexion_puis_profil(): void
    {
        $this->registerAndVerify();

        $response = $this->login();

        $response->assertOk()->assertJsonStructure(['access_token', 'token_type', 'expires_in']);
        $this->refreshCookie($response);
        $this->getJson('/api/v1/me', ['Authorization' => 'Bearer '.$response->json('access_token')])
            ->assertOk()->assertJsonPath('email_masked', 'a••••@e•••.com');
    }

    public function test_message_neutre_email_inconnu_ou_mauvais_mot_de_passe(): void
    {
        $this->registerAndVerify();

        $wrongPassword = $this->login('mauvais-mot-de-passe');
        $unknownEmail = $this->login(self::PASSWORD, 'inconnu@example.com');

        $this->assertApiError($wrongPassword, 401, 'UNAUTHENTICATED');
        $this->assertApiError($unknownEmail, 401, 'UNAUTHENTICATED');
        $this->assertSame($wrongPassword->json('error.message'), $unknownEmail->json('error.message'));
    }

    public function test_cinq_echecs_par_compte_puis_attente(): void
    {
        $this->registerAndVerify();
        for ($i = 0; $i < 5; $i++) {
            $this->login('mauvais-mot-de-passe')->assertStatus(401);
        }

        $this->assertApiError($this->login(), 429, 'RATE_LIMITED');
    }

    public function test_compte_non_verifie_ou_en_liste_d_attente(): void
    {
        $this->register()->assertStatus(202);
        $this->assertApiError($this->login(), 403, 'FORBIDDEN');

        $this->userByEmail()->forceFill(['status' => User::STATUS_WAITLISTED])->save();
        $response = $this->login();
        $this->assertApiError($response, 403, 'FORBIDDEN');
        $this->assertStringContainsString('liste d\'attente', $response->json('error.message'));
    }

    public function test_rotation_du_cookie_et_detection_de_reutilisation(): void
    {
        $first = $this->refreshCookie($this->registerAndVerify());

        $rotated = $this->refresh($first);
        $rotated->assertOk()->assertJsonStructure(['access_token']);
        $second = $this->refreshCookie($rotated);
        $this->assertNotSame($first, $second);

        // Réutilisation de l'ancien cookie (vol probable) : 401...
        $this->assertApiError($this->refresh($first), 401, 'UNAUTHENTICATED');
        // ... et toute la famille est révoquée, y compris le cookie le plus récent.
        $this->assertApiError($this->refresh($second), 401, 'UNAUTHENTICATED');
        $this->assertSame(0, RefreshToken::query()->whereNull('revoked_at')->count());
    }

    public function test_deconnexion_invalide_le_cookie(): void
    {
        $cookie = $this->refreshCookie($this->registerAndVerify());

        $this->withCredentials()->withUnencryptedCookie('bm_refresh', $cookie)->postJson('/api/v1/auth/logout')->assertNoContent();

        $this->assertApiError($this->refresh($cookie), 401, 'UNAUTHENTICATED');
    }

    public function test_jeton_absent_ou_expire(): void
    {
        $this->assertApiError($this->getJson('/api/v1/me'), 401, 'UNAUTHENTICATED');

        $token = $this->registerAndVerify()->json('access_token');
        $this->travel(16)->minutes();
        $this->assertApiError($this->getJson('/api/v1/me', ['Authorization' => 'Bearer '.$token]), 401, 'UNAUTHENTICATED');
    }

    public function test_connexion_du_staff_journalisee(): void
    {
        $this->registerAndVerify();
        $this->userByEmail()->forceFill(['role' => 'scanner'])->save();

        $this->login()->assertOk();

        $this->assertSame(1, AuditLog::query()->where('action', 'auth.staff_login')->count());
    }
}
