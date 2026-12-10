<?php

namespace Tests\Feature\Auth;

use App\Models\EmailOutbox;
use App\Models\EmailVerification;
use App\Models\Seat;
use App\Models\Ticket;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Symfony\Component\HttpFoundation\Cookie;
use Tests\TestCase;

class VerifyEmailTest extends TestCase
{
    public function test_bon_code_place_billet_et_session(): void
    {
        $response = $this->registerAndVerify();

        $response->assertOk()
            ->assertJsonPath('status', 'verified')
            ->assertJsonPath('token_type', 'bearer')
            ->assertJsonPath('expires_in', 900);

        $user = $this->userByEmail();
        $this->assertSame(User::STATUS_VERIFIED, $user->status);
        $this->assertSame(1, Seat::query()->where('user_id', $user->id)->value('id'));
        $this->assertSame('BM-0001', Ticket::query()->where('user_id', $user->id)->value('number'));
        $this->assertSame(1, EmailOutbox::query()->where('template', EmailOutbox::TEMPLATE_TICKET)->count());

        // Cookie de rafraîchissement : HttpOnly; Secure; SameSite=Strict; Path=/api/v1/auth.
        $cookie = collect($response->headers->getCookies())->first(fn (Cookie $c) => $c->getName() === 'bm_refresh');
        $this->assertNotNull($cookie);
        $this->assertTrue($cookie->isHttpOnly());
        $this->assertTrue($cookie->isSecure());
        $this->assertSame('strict', $cookie->getSameSite());
        $this->assertSame('/api/v1/auth', $cookie->getPath());

        // Le jeton ouvre bien la session, et /me ne contient que l'email masqué.
        $me = $this->getJson('/api/v1/me', ['Authorization' => 'Bearer '.$response->json('access_token')]);
        $me->assertOk()->assertExactJson([
            'id' => $user->id,
            'first_name' => 'Awa',
            'last_name' => 'Mba',
            'display_name' => null,
            'email_masked' => 'a••••@e•••.com',
            'role' => 'participant',
        ]);
        $this->assertStringNotContainsString(self::EMAIL, $response->getContent().$me->getContent());
    }

    public function test_mauvais_code_compte_les_essais_puis_bloque_15_minutes(): void
    {
        $this->register()->assertStatus(202);
        $good = $this->latestCode();
        $bad = $good === '000000' ? '111111' : '000000';

        $first = $this->verify($bad);
        $this->assertApiError($first, 422, 'VALIDATION_ERROR');
        $first->assertJsonPath('error.fields.code', 'Code incorrect. Il vous reste 4 essais.');

        $this->verify($bad);
        $this->verify($bad);
        $this->verify($bad)->assertJsonPath('error.fields.code', 'Code incorrect. Il vous reste 1 essai.');
        $fifth = $this->verify($bad);
        $this->assertApiError($fifth, 429, 'RATE_LIMITED');
        $this->assertSame('900', $fifth->headers->get('Retry-After'));

        // Même le bon code est refusé pendant le blocage.
        $this->assertApiError($this->verify($good), 429, 'RATE_LIMITED');
        $this->assertSame(0, Seat::query()->whereNotNull('user_id')->count());
    }

    public function test_code_expire_apres_10_minutes(): void
    {
        $this->register()->assertStatus(202);
        $code = $this->latestCode();

        $this->travel(11)->minutes();

        $this->assertApiError($this->verify($code), 410, 'OTP_EXPIRED');
    }

    public function test_complet_409_sans_consommer_le_code_puis_liste_d_attente(): void
    {
        // Plus qu'une place : la première personne la prend.
        DB::table('seats')->where('id', '>', 1)->delete();
        $this->registerAndVerify('premiere@example.com')->assertJsonPath('status', 'verified');

        $this->register()->assertStatus(202);
        $code = $this->latestCode();

        $this->assertApiError($this->verify($code), 409, 'SEATS_FULL');
        $this->assertNull(EmailVerification::query()->where('user_id', $this->userByEmail()->id)->value('consumed_at'));

        // Le même code sert à rejoindre la liste d'attente.
        $this->verify($code, joinWaitlist: true)
            ->assertOk()
            ->assertExactJson(['status' => 'waitlisted', 'waitlist_position' => 1]);
        $this->assertSame(User::STATUS_WAITLISTED, $this->userByEmail()->status);

        $this->register('troisieme@example.com')->assertStatus(202);
        $this->verify($this->latestCode('troisieme@example.com'), 'troisieme@example.com', true)
            ->assertJsonPath('waitlist_position', 2);
    }

    public function test_aucune_inscription_en_attente(): void
    {
        $this->assertApiError($this->verify('123456', 'inconnu@example.com'), 404, 'NOT_FOUND');
    }

    public function test_double_validation_ne_donne_qu_une_place(): void
    {
        $this->register()->assertStatus(202);
        $code = $this->latestCode();

        $this->verify($code)->assertOk();
        $this->assertApiError($this->verify($code), 404, 'NOT_FOUND');
        $this->assertSame(1, Seat::query()->whereNotNull('user_id')->count());
        $this->assertSame(1, Ticket::query()->count());
    }
}
