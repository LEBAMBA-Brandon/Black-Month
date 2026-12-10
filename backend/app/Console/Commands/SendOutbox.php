<?php

namespace App\Console\Commands;

use App\Services\Mail\OutboxSender;
use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;

#[AsCommand(name: 'outbox:send')]
class SendOutbox extends Command
{
    protected $signature = 'outbox:send {--limit= : nombre maximal d\'emails}';

    protected $description = 'Envoie les emails en attente (codes, billets).';

    public function handle(OutboxSender $sender): int
    {
        $limit = (int) ($this->option('limit') ?: config('blackmonth.outbox.batch_size'));
        [$sent, $failed] = $sender->process($limit);
        if ($sent + $failed > 0) {
            $this->info("Emails envoyés : {$sent}, en échec : {$failed}.");
        }

        return self::SUCCESS;
    }
}
