<?php

namespace App\Console\Commands;

use App\Models\User;
use App\Support\EmailCipher;
use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * Crée (ou met à jour) un compte de l'organisation. Le mot de passe est
 * demandé sans écho, ou généré et affiché UNE fois avec --generate.
 */
#[AsCommand(name: 'staff:create')]
class CreateStaff extends Command
{
    protected $signature = 'staff:create {email} {--role=super_admin : super_admin, editor ou scanner} {--first-name=Admin} {--last-name=Black Month} {--generate : génère un mot de passe aléatoire}';

    protected $description = 'Crée un compte de l\'organisation (admin, éditeur ou scanner).';

    public function handle(EmailCipher $cipher): int
    {
        $role = (string) $this->option('role');
        if (! in_array($role, User::STAFF_ROLES, true)) {
            $this->error('Rôle inconnu : '.implode(', ', User::STAFF_ROLES));

            return self::INVALID;
        }
        $email = EmailCipher::normalize((string) $this->argument('email'));
        if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
            $this->error('Adresse email invalide.');

            return self::INVALID;
        }

        $min = (int) config('blackmonth.login.staff_password_min', 14);
        $password = $this->option('generate') ? Str::password(20, symbols: false) : (string) $this->secret("Mot de passe ({$min} caractères minimum)");
        if (mb_strlen($password) < $min) {
            $this->error("Mot de passe trop court ({$min} caractères minimum).");

            return self::INVALID;
        }

        User::query()->updateOrCreate(['email_hash' => $cipher->hash($email)], [
            'email_encrypted' => $cipher->encrypt($email),
            'email_masked' => EmailCipher::mask($email),
            'password_hash' => Hash::make($password),
            'first_name' => (string) $this->option('first-name'),
            'last_name' => (string) $this->option('last-name'),
            'age_group' => 'adult',
            'role' => $role,
            'status' => User::STATUS_VERIFIED,
            'terms_version' => (string) config('blackmonth.registration.terms_version'),
            'terms_accepted_at' => now(),
            'verified_at' => now(),
        ]);

        $this->info("Compte {$role} prêt : ".EmailCipher::mask($email));
        if ($this->option('generate')) {
            $this->warn("Mot de passe (affiché une seule fois) : {$password}");
        }

        return self::SUCCESS;
    }
}
