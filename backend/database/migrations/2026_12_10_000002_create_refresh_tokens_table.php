<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Jetons de rafraîchissement (section 10.2) : rotation à chaque usage et
 * révocation de toute la « famille » si un ancien jeton est réutilisé
 * (signe d'un vol de cookie).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('refresh_tokens', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->uuid('family_id')->index();
            $table->char('token_hash', 64)->unique();       // SHA-256 du jeton, jamais le jeton
            $table->timestampTz('expires_at');
            $table->timestampTz('used_at')->nullable();     // rotation effectuée
            $table->timestampTz('revoked_at')->nullable();
            $table->timestampTz('created_at')->useCurrent();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('refresh_tokens');
    }
};
