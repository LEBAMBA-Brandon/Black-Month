<?php

namespace App\Services\Event;

use App\Models\EventSetting;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Crée la ligne event_settings (si absente) et les places 1..capacité.
 * Idempotent : relançable sans risque à chaque déploiement.
 */
final class EventSetup
{
    public function ensure(): EventSetting
    {
        /** @var EventSetting $settings */
        $settings = EventSetting::query()->firstOrCreate(['id' => 1], [
            'name' => config('blackmonth.event.name'),
            'venue' => config('blackmonth.event.venue'),
            'capacity' => (int) config('blackmonth.event.capacity'),
            'registration_open' => true,
            'opens_at' => Carbon::parse((string) config('blackmonth.event.opens_at'))->utc(),
            'closes_at' => Carbon::parse((string) config('blackmonth.event.closes_at'))->utc(),
        ]);

        // Augmenter le plafond crée de nouvelles places ; on ne supprime
        // jamais de place ici (section 5.1).
        DB::statement(
            'INSERT INTO seats (id) SELECT generate_series(1, ?) ON CONFLICT (id) DO NOTHING',
            [$settings->capacity],
        );

        return $settings;
    }
}
