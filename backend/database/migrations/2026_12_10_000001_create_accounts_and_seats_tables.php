<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Lot « Inscription » : comptes, codes, places, liste d'attente, billets,
 * réglages de l'événement, file d'emails et journal d'audit (section 7).
 *
 * Écart assumé avec le cahier : l'email chiffré et son empreinte sont en
 * texte (base64 / hexadécimal) et non en bytea, car PDO PostgreSQL gère mal
 * les octets bruts. Le niveau de sécurité est identique.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('users', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->text('email_encrypted');                 // AES-256-GCM, base64
            $table->char('email_hash', 64)->unique();       // HMAC-SHA256, hex
            $table->string('email_masked');                 // b••••@g•••.com
            $table->string('password_hash');                // Argon2id
            $table->string('first_name', 60);
            $table->string('last_name', 60);
            $table->string('display_name', 40)->nullable();
            $table->text('phone_encrypted')->nullable();
            $table->string('organization', 120)->nullable();
            $table->string('age_group', 16);
            $table->string('role', 16)->default('participant');
            $table->string('status', 16)->default('pending');
            $table->string('terms_version', 40);
            $table->timestampTz('terms_accepted_at');
            $table->boolean('parental_consent')->default(false);
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('verified_at')->nullable();

            $table->index(['status', 'created_at']);       // purge des comptes pending
        });
        DB::statement("ALTER TABLE users ADD CONSTRAINT users_age_group_check CHECK (age_group IN ('under_18','adult'))");
        DB::statement("ALTER TABLE users ADD CONSTRAINT users_role_check CHECK (role IN ('participant','scanner','editor','super_admin'))");
        DB::statement("ALTER TABLE users ADD CONSTRAINT users_status_check CHECK (status IN ('pending','verified','waitlisted','disabled'))");

        Schema::create('email_verifications', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->char('code_hash', 64);                  // le code n'est jamais stocké en clair
            $table->unsignedSmallInteger('attempts')->default(0);
            $table->timestampTz('expires_at');
            $table->timestampTz('locked_until')->nullable(); // 5 échecs : 15 min de blocage
            $table->timestampTz('consumed_at')->nullable();
            $table->timestampTz('created_at')->useCurrent();
        });

        // Places numérotées 1..capacité, créées à l'avance (section 5.1).
        Schema::create('seats', function (Blueprint $table) {
            $table->unsignedInteger('id')->primary();
            $table->foreignUuid('user_id')->nullable()->unique()->constrained()->nullOnDelete();
            $table->timestampTz('assigned_at')->nullable();
        });

        DB::statement('CREATE TABLE waitlist (
            user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
            position bigserial NOT NULL,
            offered_at timestamptz,
            offer_expires_at timestamptz
        )');
        DB::statement('CREATE INDEX waitlist_position_index ON waitlist (position)');

        Schema::create('tickets', function (Blueprint $table) {
            $table->uuid('id')->primary();                  // contenu du QR (avec la signature)
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->string('number', 16)->unique();         // BM-0042
            $table->string('status', 16)->default('active');
            $table->timestampTz('checked_in_at')->nullable();
            $table->foreignUuid('checked_in_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampTz('issued_at')->useCurrent();
        });
        DB::statement("ALTER TABLE tickets ADD CONSTRAINT tickets_status_check CHECK (status IN ('active','checked_in','revoked'))");
        DB::statement("CREATE UNIQUE INDEX one_live_ticket_per_user ON tickets (user_id) WHERE status <> 'revoked'");

        Schema::create('event_settings', function (Blueprint $table) {
            $table->unsignedSmallInteger('id')->primary()->default(1);
            $table->string('name');
            $table->string('venue');
            $table->unsignedInteger('capacity')->default(300);
            $table->boolean('registration_open')->default(true);
            $table->timestampTz('opens_at');
            $table->timestampTz('closes_at');
            $table->string('manual_state', 16)->nullable();
            $table->timestampTz('updated_at')->useCurrent();
        });
        DB::statement('ALTER TABLE event_settings ADD CONSTRAINT event_settings_single_row CHECK (id = 1)');
        DB::statement("ALTER TABLE event_settings ADD CONSTRAINT event_settings_manual_state_check CHECK (manual_state IN ('waiting','open','closed'))");

        Schema::create('email_outbox', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->nullable()->constrained()->cascadeOnDelete();
            $table->string('template', 32);                 // otp, ticket, waitlist_offer
            $table->jsonb('payload');
            $table->string('status', 16)->default('queued');
            $table->unsignedSmallInteger('attempts')->default(0);
            $table->text('last_error')->nullable();
            $table->timestampTz('next_try_at')->useCurrent();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('sent_at')->nullable();

            $table->index(['status', 'next_try_at']);
        });
        DB::statement("ALTER TABLE email_outbox ADD CONSTRAINT email_outbox_status_check CHECK (status IN ('queued','sent','failed'))");

        // Journal en ajout seul (section 10.5) : aucune route ne le modifie.
        Schema::create('audit_log', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->foreignUuid('actor_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('action', 64);
            $table->uuid('target_id')->nullable();          // sans clé étrangère
            $table->jsonb('meta')->default('{}');
            $table->char('ip_hash', 64)->nullable();
            $table->timestampTz('created_at')->useCurrent();

            $table->index(['actor_id', 'created_at']);
            $table->index('target_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('audit_log');
        Schema::dropIfExists('email_outbox');
        Schema::dropIfExists('event_settings');
        Schema::dropIfExists('tickets');
        DB::statement('DROP TABLE IF EXISTS waitlist');
        Schema::dropIfExists('seats');
        Schema::dropIfExists('email_verifications');
        Schema::dropIfExists('users');
    }
};
