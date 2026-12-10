<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Lot « Jeux » (version de démonstration) : deux jeux, « quiz » (vrai ou
 * faux chronométré) et « qcm » (4 choix), rejouables ; on garde chaque
 * partie pour le meilleur score, le temps de jeu et le classement.
 *
 * Les textes sont bilingues (anglais par défaut, français).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('games', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('code', 16)->unique();           // quiz, qcm
            $table->string('title_en');
            $table->string('title_fr');
            $table->text('description_en');
            $table->text('description_fr');
            $table->unsignedSmallInteger('seconds_per_question')->default(15);
            $table->unsignedSmallInteger('questions_per_session')->default(10);
            $table->unsignedSmallInteger('position')->default(0);
            $table->string('status', 16)->default('active');
        });
        DB::statement("ALTER TABLE games ADD CONSTRAINT games_status_check CHECK (status IN ('active','hidden'))");

        Schema::create('game_questions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('game_id')->constrained()->cascadeOnDelete();
            $table->string('slug', 64)->unique();            // identifiant stable du contenu
            $table->text('prompt_en');
            $table->text('prompt_fr');
            $table->jsonb('choices');                       // [{"id":"a","en":"...","fr":"..."}]
            $table->string('answer_id', 8);                 // jamais envoyé avant la réponse
            $table->text('explanation_en');
            $table->text('explanation_fr');
            $table->unsignedSmallInteger('points')->default(100);
            $table->unsignedSmallInteger('position')->default(0);
        });

        Schema::create('game_sessions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('game_id')->constrained()->cascadeOnDelete();
            $table->jsonb('question_ids');                  // ordre tiré au sort
            $table->unsignedInteger('score')->default(0);
            $table->unsignedSmallInteger('correct_count')->default(0);
            $table->unsignedSmallInteger('answered_count')->default(0);
            $table->unsignedSmallInteger('streak')->default(0);
            $table->unsignedSmallInteger('best_streak')->default(0);
            $table->timestampTz('started_at');
            $table->timestampTz('last_event_at');           // chrono serveur de la question en cours
            $table->timestampTz('finished_at')->nullable();
            $table->unsignedInteger('duration_ms')->nullable();

            $table->index(['user_id', 'game_id', 'score']);
            $table->index(['game_id', 'finished_at']);
        });

        Schema::create('game_answers', function (Blueprint $table) {
            $table->foreignUuid('session_id')->constrained('game_sessions')->cascadeOnDelete();
            $table->foreignUuid('question_id')->constrained('game_questions')->cascadeOnDelete();
            $table->string('choice_id', 8)->nullable();     // null : temps écoulé
            $table->boolean('is_correct');
            $table->unsignedSmallInteger('points');
            $table->unsignedInteger('time_ms');
            $table->timestampTz('answered_at');

            $table->primary(['session_id', 'question_id']); // 1 réponse par question et par partie
            $table->index('question_id');                   // statistiques de l'admin
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('game_answers');
        Schema::dropIfExists('game_sessions');
        Schema::dropIfExists('game_questions');
        Schema::dropIfExists('games');
    }
};
