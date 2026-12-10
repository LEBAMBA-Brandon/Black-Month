<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * @property string $id
 * @property string $game_id
 * @property string $slug
 * @property string $prompt_en
 * @property string $prompt_fr
 * @property list<array{id: string, en: string, fr: string}> $choices
 * @property string $answer_id
 * @property string $explanation_en
 * @property string $explanation_fr
 * @property int $points
 */
class GameQuestion extends Model
{
    use HasUuids;

    public $timestamps = false;

    protected $fillable = ['game_id', 'slug', 'prompt_en', 'prompt_fr', 'choices', 'answer_id', 'explanation_en', 'explanation_fr', 'points', 'position'];

    /** La bonne réponse ne doit jamais partir par erreur dans une réponse JSON. */
    protected $hidden = ['answer_id', 'explanation_en', 'explanation_fr'];

    protected function casts(): array
    {
        return ['choices' => 'array', 'points' => 'integer', 'position' => 'integer'];
    }

    public function game(): BelongsTo
    {
        return $this->belongsTo(Game::class);
    }
}
