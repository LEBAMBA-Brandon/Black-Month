<?php

namespace Database\Seeders;

use App\Services\Event\EventSetup;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /** Réglages de l'événement, 300 places et les deux jeux (aucune donnée personnelle). */
    public function run(EventSetup $setup): void
    {
        $setup->ensure();
        $this->call(GameSeeder::class);
    }
}
