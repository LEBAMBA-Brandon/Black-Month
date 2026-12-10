<?php

namespace Tests\Feature\Event;

use App\Models\EventSetting;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class EventStatusTest extends TestCase
{
    public function test_contrat_de_la_reponse(): void
    {
        $this->getJson('/api/v1/event/status')
            ->assertOk()
            ->assertHeader('Cache-Control', 'no-store, private')
            ->assertJsonStructure(['server_time', 'state', 'opens_at', 'closes_at', 'seats_remaining', 'registration_open'])
            ->assertJsonPath('seats_remaining', 300)
            ->assertJsonPath('registration_open', true);
    }

    public function test_etat_calcule_par_le_serveur(): void
    {
        EventSetting::query()->update([
            'opens_at' => Carbon::parse('2027-02-01T08:00:00Z'),
            'closes_at' => Carbon::parse('2027-02-01T18:00:00Z'),
        ]);

        $this->travelTo(Carbon::parse('2027-02-01T07:59:59Z'));
        $this->getJson('/api/v1/event/status')->assertJsonPath('state', 'waiting')
            ->assertJsonPath('server_time', '2027-02-01T07:59:59.000Z')
            ->assertJsonPath('opens_at', '2027-02-01T08:00:00Z');

        $this->travelTo(Carbon::parse('2027-02-01T08:00:00Z'));
        $this->getJson('/api/v1/event/status')->assertJsonPath('state', 'open');

        $this->travelTo(Carbon::parse('2027-02-01T18:00:00Z'));
        $this->getJson('/api/v1/event/status')->assertJsonPath('state', 'closed');

        // Forçage manuel du super-admin.
        EventSetting::query()->update(['manual_state' => 'open']);
        $this->getJson('/api/v1/event/status')->assertJsonPath('state', 'open');
    }

    public function test_compteur_de_places(): void
    {
        $this->registerAndVerify();

        $this->getJson('/api/v1/event/status')->assertJsonPath('seats_remaining', 299);
    }

    public function test_route_inconnue_au_format_d_erreur(): void
    {
        $this->assertApiError($this->getJson('/api/v1/nexiste-pas'), 404, 'NOT_FOUND');
    }
}
