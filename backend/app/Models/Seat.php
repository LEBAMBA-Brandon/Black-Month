<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Une des places numérotées 1..capacité (section 5.1).
 *
 * @property int $id
 * @property string|null $user_id
 * @property Carbon|null $assigned_at
 */
class Seat extends Model
{
    public $timestamps = false;

    public $incrementing = false;

    protected $fillable = ['id', 'user_id', 'assigned_at'];

    protected function casts(): array
    {
        return ['assigned_at' => 'datetime'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
