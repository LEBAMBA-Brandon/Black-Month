<?php

namespace Database\Seeders;

use App\Services\Event\EventSetup;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /** Réglages de l'événement et 300 places (aucune donnée personnelle). */
    public function run(EventSetup $setup): void
    {
        $setup->ensure();
    }
}
