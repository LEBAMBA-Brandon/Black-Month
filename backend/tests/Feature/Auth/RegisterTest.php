<?php

namespace Tests\Feature\Auth;

use App\Models\EmailOutbox;
use App\Models\EventSetting;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class RegisterTest extends TestCase
{
    public function test_cree_un_compte_pending_sans_email_en_clair(): void
    {
        $this->register()
            ->assertStatus(202)
            ->assertExactJson(['message' => 'Si ce compte existe, un email a été envoyé.', 'resend_available_in' => 60]);

        $user = $this->userByEmail();
        $this->assertNotNull($user);
        $this->assertSame(User::STATUS_PENDING, $user->status);
        $this->assertSame('a••••@e•••.com', $user->email_masked);
        $this->assertTrue(Hash::check(self::PASSWORD, $user->password_hash));
        $this->assertStringStartsWith('$argon2id$', $user->password_hash);

        // Aucune colonne de la base ne contient l'email ni le téléphone en clair.
        $row = json_encode(DB::table('users')->first(), JSON_UNESCAPED_UNICODE);
        $this->assertStringNotContainsString(self::EMAIL, $row);
        $this->assertStringNotContainsString('24177123456', $row);

        // Le code est en file, chiffré : jamais en clair en base.
        $outbox = DB::table('email_outbox')->where('template', EmailOutbox::TEMPLATE_OTP)->first();
        $this->assertMatchesRegularExpression('/^\d{6}$/', $this->latestCode());
        $this->assertStringNotContainsString($this->latestCode(), (string) $outbox->payload);
        $this->assertSame(0, DB::table('seats')->whereNotNull('user_id')->count(), 'aucune place avant le code (F-04)');
    }

    public function test_email_deja_inscrit_meme_reponse_et_rien_ne_change(): void
    {
        $this->register()->assertStatus(202);
        $before = $this->userByEmail();

        $second = $this->register(self::EMAIL, ['password' => 'un-autre-mot-de-passe', 'first_name' => 'Pirate']);

        $second->assertStatus(202)->assertExactJson(['message' => 'Si ce compte existe, un email a été envoyé.', 'resend_available_in' => 60]);
        $this->assertSame(1, User::query()->count());
        $after = $this->userByEmail();
        $this->assertSame('Awa', $after->first_name, 'un tiers ne peut pas modifier une inscription en cours');
        $this->assertSame($before->password_hash, $after->password_hash);
    }

    public function test_erreurs_de_validation_en_francais_champ_par_champ(): void
    {
        $response = $this->postJson('/api/v1/auth/register', $this->registrationPayload([
            'first_name' => 'R2D2',
            'email' => 'pas-un-email',
            'password' => 'court',
            'phone' => '12ab',
            'accept_terms' => false,
        ]));

        $this->assertApiError($response, 422, 'VALIDATION_ERROR');
        $response->assertJsonPath('error.fields.first_name', 'Le prénom : lettres, espaces, tirets et apostrophes uniquement.')
            ->assertJsonPath('error.fields.email', 'Adresse email invalide.')
            ->assertJsonPath('error.fields.password', 'Le mot de passe doit contenir au moins 10 caractères.')
            ->assertJsonPath('error.fields.phone', 'Numéro invalide (exemple : +241 77 12 34 56).')
            ->assertJsonPath('error.fields.accept_terms', 'Vous devez accepter les conditions pour vous inscrire.');
    }

    public function test_accord_parental_obligatoire_pour_les_moins_de_18_ans(): void
    {
        $response = $this->register(self::EMAIL, ['age_group' => 'under_18', 'parental_consent' => false]);

        $this->assertApiError($response, 422, 'VALIDATION_ERROR');
        $response->assertJsonPath('error.fields.parental_consent', 'L\'accord d\'un parent ou d\'un tuteur est obligatoire.');

        $this->register(self::EMAIL, ['age_group' => 'under_18', 'parental_consent' => true])->assertStatus(202);
        $this->assertTrue($this->userByEmail()->parental_consent);
    }

    public function test_mot_de_passe_trop_courant_refuse(): void
    {
        $password = 'motdepasse123';
        $sha1 = strtoupper(sha1($password));
        $this->pwnedBody = substr($sha1, 5).':48211';

        $response = $this->register(self::EMAIL, ['password' => $password]);

        $this->assertApiError($response, 422, 'VALIDATION_ERROR');
        $response->assertJsonPath('error.fields.password', 'Ce mot de passe est trop courant ou a déjà fuité. Choisissez-en un autre.');
    }

    public function test_turnstile_refuse(): void
    {
        $this->turnstileOk = false;

        $this->assertApiError($this->register(), 400, 'TURNSTILE_FAILED');
        $this->assertNull($this->userByEmail());
    }

    public function test_inscriptions_fermees(): void
    {
        EventSetting::query()->update(['registration_open' => false]);

        $this->assertApiError($this->register(), 403, 'REGISTRATION_CLOSED');
    }

    public function test_cinq_inscriptions_par_ip_et_par_heure(): void
    {
        for ($i = 1; $i <= 5; $i++) {
            $this->register("personne{$i}@example.com")->assertStatus(202);
        }

        $response = $this->register('personne6@example.com');

        $this->assertApiError($response, 429, 'RATE_LIMITED');
        $this->assertNotNull($response->headers->get('Retry-After'));
    }

    public function test_version_des_cgu_perimee(): void
    {
        $response = $this->register(self::EMAIL, ['terms_version' => '2020-01-01']);

        $this->assertApiError($response, 422, 'VALIDATION_ERROR');
        $this->assertStringContainsString('rechargez la page', $response->json('error.fields.terms_version'));
    }
}
