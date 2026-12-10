<?php

namespace Tests\Feature\Admin;

use App\Models\EventSetting;
use App\Models\User;
use App\Services\Auth\JwtService;
use App\Support\EmailCipher;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AdminTest extends TestCase
{
    private function adminToken(string $role = 'super_admin'): string
    {
        $cipher = app(EmailCipher::class);
        $admin = User::query()->create([
            'email_encrypted' => $cipher->encrypt('admin@example.com'),
            'email_hash' => $cipher->hash('admin@example.com'),
            'email_masked' => EmailCipher::mask('admin@example.com'),
            'password_hash' => Hash::make('un-mot-de-passe-staff'),
            'first_name' => 'Admin',
            'last_name' => 'BM',
            'age_group' => 'adult',
            'role' => $role,
            'status' => User::STATUS_VERIFIED,
            'terms_version' => 'x',
            'terms_accepted_at' => now(),
            'verified_at' => now(),
        ]);

        return app(JwtService::class)->issue($admin);
    }

    public function test_participants_cannot_reach_the_admin(): void
    {
        $token = (string) $this->registerAndVerify()->json('access_token');

        $this->assertApiError($this->withToken($token)->getJson('/api/v1/admin/dashboard'), 403, 'FORBIDDEN');
        $this->assertApiError($this->withToken($this->adminToken('scanner'))->postJson('/api/v1/admin/event/demo'), 403, 'FORBIDDEN');
    }

    public function test_dashboard_counts_participants(): void
    {
        $this->registerAndVerify();
        $this->register('attente@example.com');

        $response = $this->withToken($this->adminToken())->getJson('/api/v1/admin/dashboard')->assertOk();
        $this->assertSame(1, $response->json('participants.verified'));
        $this->assertSame(1, $response->json('participants.pending'));
        $this->assertSame(299, $response->json('event.seats_remaining'));
        $this->assertCount(7, $response->json('registrations_last_7_days'));
        $this->assertSame(['quiz', 'qcm'], array_column($response->json('games.per_game'), 'code'));
    }

    public function test_demo_opens_the_event_in_ten_minutes_and_is_audited(): void
    {
        $response = $this->withToken($this->adminToken())->postJson('/api/v1/admin/event/demo', ['minutes' => 10])->assertOk();

        $this->assertSame('waiting', $response->json('state'));
        $opens = EventSetting::current()->opens_at;
        $this->assertTrue($opens->between(now()->addMinutes(10), now()->addMinutes(12)));
        $this->assertDatabaseHas('audit_log', ['action' => 'event.demo']);
    }

    public function test_admin_can_force_the_state_and_validate_dates(): void
    {
        $token = $this->adminToken('editor');
        $this->withToken($token)->patchJson('/api/v1/admin/event', ['manual_state' => 'open'])->assertOk()->assertJsonPath('state', 'open');

        $bad = $this->withToken($token)->patchJson('/api/v1/admin/event', [
            'opens_at' => '2027-02-02T10:00:00Z', 'closes_at' => '2027-02-01T10:00:00Z',
        ]);
        $this->assertApiError($bad, 422, 'VALIDATION_ERROR');
        $bad->assertJsonStructure(['error' => ['fields' => ['closes_at']]]);
    }

    public function test_participant_list_masks_emails_and_searches(): void
    {
        $this->registerAndVerify();
        $this->registerAndVerify('kofi@example.com');
        $token = $this->adminToken();

        $all = $this->withToken($token)->getJson('/api/v1/admin/participants')->assertOk();
        $this->assertSame(2, $all->json('meta.total'));
        $this->assertStringNotContainsString('example.com', (string) json_encode($all->json()));

        $found = $this->withToken($token)->getJson('/api/v1/admin/participants?q=kofi@example.com')->assertOk();
        $this->assertSame(1, $found->json('meta.total'));
        $this->assertSame(1, $this->withToken($token)->getJson('/api/v1/admin/participants?q=BM-0001')->json('meta.total'));
    }
}
