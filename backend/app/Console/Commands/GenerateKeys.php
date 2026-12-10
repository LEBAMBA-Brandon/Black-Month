<?php

namespace App\Console\Commands;

use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;

/**
 * Génère les clés secrètes du .env (section 10.4). Avec --write, les ajoute
 * au fichier .env si elles n'y sont pas encore (n'écrase jamais une clé :
 * la perdre rendrait les emails chiffrés illisibles).
 */
#[AsCommand(name: 'blackmonth:keys')]
class GenerateKeys extends Command
{
    protected $signature = 'blackmonth:keys {--write : ajoute les clés manquantes au fichier .env}';

    protected $description = 'Génère les clés de chiffrement, de hachage, des billets et du JWT.';

    private const KEYS = ['BM_DATA_ENCRYPTION_KEY', 'BM_EMAIL_HASH_KEY', 'BM_TICKET_HMAC_KEY', 'BM_JWT_SECRET'];

    public function handle(): int
    {
        $lines = [];
        foreach (self::KEYS as $name) {
            $lines[$name] = $name.'=base64:'.base64_encode(random_bytes(32));
        }

        if (! $this->option('write')) {
            $this->line(implode(PHP_EOL, $lines));

            return self::SUCCESS;
        }

        $path = base_path('.env');
        $env = is_file($path) ? (string) file_get_contents($path) : '';
        $added = 0;
        foreach ($lines as $name => $line) {
            if (preg_match('/^'.$name.'=.+$/m', $env) === 1) {
                continue;
            }
            $env = preg_replace('/^'.$name.'=\s*$/m', '', $env) ?? $env;
            $env = rtrim($env).PHP_EOL.$line.PHP_EOL;
            $added++;
        }
        file_put_contents($path, $env);
        $this->info("Clés ajoutées au .env : {$added} (les clés existantes sont conservées).");

        return self::SUCCESS;
    }
}
