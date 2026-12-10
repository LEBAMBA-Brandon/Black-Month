<?php

namespace App\Console\Commands;

use App\Services\Admin\AdminService;
use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;

/** Simulation de la présentation : l'événement commence dans N minutes. */
#[AsCommand(name: 'event:demo')]
class StartDemo extends Command
{
    protected $signature = 'event:demo {minutes=10 : minutes avant l\'ouverture (0 = tout de suite)} {--duration=120 : durée en minutes}';

    protected $description = 'Simulation : l\'événement ouvre dans N minutes (10 par défaut).';

    public function handle(AdminService $admin): int
    {
        $minutes = max(0, min(1440, (int) $this->argument('minutes')));
        $admin->startDemo(null, $minutes, max(5, (int) $this->option('duration')));
        $this->info($minutes === 0 ? 'Les jeux sont ouverts.' : "L'événement ouvre dans environ {$minutes} min.");

        return self::SUCCESS;
    }
}
