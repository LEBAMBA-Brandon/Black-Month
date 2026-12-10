<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Carbon;

/**
 * Réglages de l'événement : une seule ligne (id = 1).
 *
 * @property int $id
 * @property string $name
 * @property string $venue
 * @property int $capacity
 * @property bool $registration_open
 * @property Carbon $opens_at
 * @property Carbon $closes_at
 * @property string|null $manual_state
 */
class EventSetting extends Model
{
    public $timestamps = false;

    public $incrementing = false;

    protected $fillable = ['id', 'name', 'venue', 'capacity', 'registration_open', 'opens_at', 'closes_at', 'manual_state', 'updated_at'];

    protected function casts(): array
    {
        return [
            'capacity' => 'integer',
            'registration_open' => 'boolean',
            'opens_at' => 'datetime',
            'closes_at' => 'datetime',
            'updated_at' => 'datetime',
        ];
    }

    public static function current(): self
    {
        return self::query()->findOrFail(1);
    }
}
