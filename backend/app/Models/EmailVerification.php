<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Code à 6 chiffres envoyé par email (F-03). Seule son empreinte est stockée.
 *
 * @property string $id
 * @property string $user_id
 * @property string $code_hash
 * @property int $attempts
 * @property Carbon $expires_at
 * @property Carbon|null $locked_until
 * @property Carbon|null $consumed_at
 * @property Carbon $created_at
 */
class EmailVerification extends Model
{
    use HasUuids;

    public $timestamps = false;

    protected $fillable = ['user_id', 'code_hash', 'attempts', 'expires_at', 'locked_until', 'consumed_at', 'created_at'];

    protected $hidden = ['code_hash'];

    protected function casts(): array
    {
        return [
            'attempts' => 'integer',
            'expires_at' => 'datetime',
            'locked_until' => 'datetime',
            'consumed_at' => 'datetime',
            'created_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
