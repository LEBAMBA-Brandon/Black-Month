<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Billet d'entrée. Son identifiant (UUID aléatoire) est signé dans le QR.
 *
 * @property string $id
 * @property string $user_id
 * @property string $number
 * @property string $status
 * @property Carbon $issued_at
 */
class Ticket extends Model
{
    use HasUuids;

    public const STATUS_ACTIVE = 'active';

    public $timestamps = false;

    protected $fillable = ['user_id', 'number', 'status', 'checked_in_at', 'checked_in_by', 'issued_at'];

    protected function casts(): array
    {
        return [
            'checked_in_at' => 'datetime',
            'issued_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
