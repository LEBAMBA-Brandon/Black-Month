<?php

use Illuminate\Support\Facades\Schedule;

/*
| Tâches planifiées. Sur le serveur : un service lance « php artisan
| schedule:work » (ou une ligne cron « * * * * * php artisan schedule:run »).
*/

// Codes et billets : envoyés en quelques secondes.
Schedule::command('outbox:send')->everyTenSeconds()->withoutOverlapping();

// Comptes jamais vérifiés : supprimés après 24 h (F-04).
Schedule::command('registrations:purge')->hourly()->withoutOverlapping();
