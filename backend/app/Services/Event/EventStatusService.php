<?php

namespace App\Services\Event;

use App\Models\EventSetting;

/**
 * État de l'événement (section 5.3) : waiting / open / closed, calculé à
 * partir de opens_at, closes_at et d'un éventuel forçage du super-admin.
 * Le front anime le compte à rebours avec l'heure du SERVEUR.
 */
final class EventStatusService
{
    public function __construct(private readonly SeatAllocator $seats) {}

    public function state(?EventSetting $settings = null): string
    {
        $settings ??= EventSetting::current();
        if ($settings->manual_state !== null) {
            return $settings->manual_state;
        }
        $now = now();

        return match (true) {
            $now->lt($settings->opens_at) => 'waiting',
            $now->lt($settings->closes_at) => 'open',
            default => 'closed',
        };
    }

    /** @return array<string, mixed> */
    public function snapshot(): array
    {
        $settings = EventSetting::current();

        return [
            'server_time' => now()->utc()->format('Y-m-d\TH:i:s.v\Z'),
            'state' => $this->state($settings),
            'opens_at' => $settings->opens_at->utc()->format('Y-m-d\TH:i:s\Z'),
            'closes_at' => $settings->closes_at->utc()->format('Y-m-d\TH:i:s\Z'),
            'seats_remaining' => $this->seats->remaining(),
            'registration_open' => $settings->registration_open,
        ];
    }
}
