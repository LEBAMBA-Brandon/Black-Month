<?php

namespace App\Console\Commands;

use App\Services\Registration\RegistrationService;
use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;

#[AsCommand(name: 'registrations:purge')]
class PurgePendingRegistrations extends Command
{
    protected $signature = 'registrations:purge';

    protected $description = 'Supprime les comptes non vérifiés depuis plus de 24 h (F-04).';

    public function handle(RegistrationService $registration): int
    {
        $count = $registration->purgeExpiredPending();
        $this->info("Comptes non vérifiés supprimés : {$count}.");

        return self::SUCCESS;
    }
}
