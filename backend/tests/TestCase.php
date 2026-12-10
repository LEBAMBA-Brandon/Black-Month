<?php

namespace Tests;

use App\Models\EmailOutbox;
use App\Models\User;
use App\Support\EmailCipher;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Http;
use Illuminate\Testing\TestResponse;

/**
 * Base des tests : PostgreSQL réel (verrous inclus), événement et places
 * créés par le seeder, appels externes (Turnstile, Have I Been Pwned)
 * simulés : aucun test ne sort sur Internet.
 */
abstract class TestCase extends BaseTestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    protected const EMAIL = 'awa.mba@example.com';

    protected const PASSWORD = 'une-phrase-solide-42';

    /** Réponse simulée de Cloudflare Turnstile. */
    protected bool $turnstileOk = true;

    /** Réponse simulée de Have I Been Pwned (vide : mot de passe jamais fuité). */
    protected string $pwnedBody = '';

    protected function setUp(): void
    {
        parent::setUp();
        // Les tests existants vérifient les messages en français.
        $this->withHeader('Accept-Language', 'fr');
        Http::preventStrayRequests();
        Http::fake([
            'challenges.cloudflare.com/*' => fn () => Http::response(['success' => $this->turnstileOk]),
            'api.pwnedpasswords.com/*' => fn () => Http::response($this->pwnedBody),
        ]);
    }

    /**
     * Chaque requête de test repart d'une garde vierge, comme en production :
     * sinon l'utilisateur du premier jeton resterait en cache dans l'appli.
     */
    public function call($method, $uri, $parameters = [], $cookies = [], $files = [], $server = [], $content = null)
    {
        $this->app['auth']->forgetGuards();

        return parent::call($method, $uri, $parameters, $cookies, $files, $server, $content);
    }

    /** @return array<string, mixed> */
    protected function registrationPayload(array $overrides = []): array
    {
        return array_merge([
            'first_name' => 'Awa',
            'last_name' => 'Mba',
            'email' => self::EMAIL,
            'password' => self::PASSWORD,
            'phone' => '+24177123456',
            'organization' => 'Université Omar Bongo',
            'age_group' => 'adult',
            'accept_terms' => true,
            'parental_consent' => false,
            'terms_version' => config('blackmonth.registration.terms_version'),
            'turnstile_token' => 'jeton-turnstile',
        ], $overrides);
    }

    protected function register(string $email = self::EMAIL, array $overrides = []): TestResponse
    {
        return $this->postJson('/api/v1/auth/register', $this->registrationPayload(['email' => $email] + $overrides));
    }

    protected function userByEmail(string $email = self::EMAIL): ?User
    {
        return User::query()->where('email_hash', app(EmailCipher::class)->hash($email))->first();
    }

    /** Dernier code mis en file pour cet utilisateur (déchiffré, comme le worker). */
    protected function latestCode(string $email = self::EMAIL): string
    {
        $user = $this->userByEmail($email);
        $item = EmailOutbox::query()
            ->where('user_id', $user?->id)
            ->where('template', EmailOutbox::TEMPLATE_OTP)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->firstOrFail();

        return Crypt::decryptString($item->payload['code']);
    }

    protected function verify(string $code, string $email = self::EMAIL, bool $joinWaitlist = false): TestResponse
    {
        return $this->postJson('/api/v1/auth/verify-email', [
            'email' => $email,
            'code' => $code,
            'join_waitlist' => $joinWaitlist,
        ]);
    }

    /** Inscription complète : renvoie la réponse de verify-email. */
    protected function registerAndVerify(string $email = self::EMAIL): TestResponse
    {
        $this->register($email)->assertStatus(202);

        return $this->verify($this->latestCode($email), $email);
    }

    protected function assertApiError(TestResponse $response, int $status, string $code): void
    {
        $response->assertStatus($status)->assertJsonPath('error.code', $code);
        $this->assertIsString($response->json('error.message'));
    }
}
