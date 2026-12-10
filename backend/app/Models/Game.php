<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property string $id
 * @property string $code
 * @property string $title_en
 * @property string $title_fr
 * @property string $description_en
 * @property string $description_fr
 * @property int $seconds_per_question
 * @property int $questions_per_session
 * @property int $position
 * @property string $status
 */
class Game extends Model
{
    use HasUuids;

    public $timestamps = false;

    protected $fillable = ['code', 'title_en', 'title_fr', 'description_en', 'description_fr', 'seconds_per_question', 'questions_per_session', 'position', 'status'];

    protected function casts(): array
    {
        return ['seconds_per_question' => 'integer', 'questions_per_session' => 'integer', 'position' => 'integer'];
    }

    public function questions(): HasMany
    {
        return $this->hasMany(GameQuestion::class);
    }
}
