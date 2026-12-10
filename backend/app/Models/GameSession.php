<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Une partie d'un joueur. Le score est toujours calculé par le serveur.
 *
 * @property string $id
 * @property string $user_id
 * @property string $game_id
 * @property list<string> $question_ids
 * @property int $score
 * @property int $correct_count
 * @property int $answered_count
 * @property int $streak
 * @property int $best_streak
 * @property Carbon $started_at
 * @property Carbon $last_event_at
 * @property Carbon|null $finished_at
 * @property int|null $duration_ms
 */
class GameSession extends Model
{
    use HasUuids;

    public $timestamps = false;

    protected $fillable = ['user_id', 'game_id', 'question_ids', 'score', 'correct_count', 'answered_count', 'streak', 'best_streak', 'started_at', 'last_event_at', 'finished_at', 'duration_ms'];

    protected function casts(): array
    {
        return [
            'question_ids' => 'array',
            'score' => 'integer',
            'correct_count' => 'integer',
            'answered_count' => 'integer',
            'streak' => 'integer',
            'best_streak' => 'integer',
            'started_at' => 'datetime',
            'last_event_at' => 'datetime',
            'finished_at' => 'datetime',
            'duration_ms' => 'integer',
        ];
    }

    public function game(): BelongsTo
    {
        return $this->belongsTo(Game::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
