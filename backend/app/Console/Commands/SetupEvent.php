<?php

namespace App\Console\Commands;

use App\Services\Event\EventSetup;
use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;

#[AsCommand(name: 'event:setup')]
class SetupEvent extends Command
{
    protected $signature = 'event:setup';

    protected $description = 'Crée les réglages de l\'événement et les places (idempotent).';

    public function handle(EventSetup $setup): int
    {
        $settings = $setup->ensure();
        $this->info("Événement « {$settings->name} » prêt : {$settings->capacity} places.");

        return self::SUCCESS;
    }
}
