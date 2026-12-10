<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Journal d'audit en ajout seul (section 10.5).
 *
 * @property int $id
 * @property string|null $actor_id
 * @property string $action
 * @property string|null $target_id
 * @property array<string, mixed> $meta
 */
class AuditLog extends Model
{
    protected $table = 'audit_log';

    public $timestamps = false;

    protected $fillable = ['actor_id', 'action', 'target_id', 'meta', 'ip_hash'];

    protected function casts(): array
    {
        return ['meta' => 'array', 'created_at' => 'datetime'];
    }
}
