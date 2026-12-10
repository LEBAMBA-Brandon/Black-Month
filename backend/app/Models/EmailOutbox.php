<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;

/**
 * Email en attente d'envoi. Le worker (php artisan outbox:send) le lit avec
 * SKIP LOCKED : aucun email perdu si le fournisseur ne répond pas.
 *
 * @property string $id
 * @property string|null $user_id
 * @property string $template
 * @property array<string, mixed> $payload
 * @property string $status
 * @property int $attempts
 * @property Carbon $next_try_at
 * @property Carbon|null $sent_at
 */
class EmailOutbox extends Model
{
    use HasUuids;

    public const TEMPLATE_OTP = 'otp';

    public const TEMPLATE_TICKET = 'ticket';

    protected $table = 'email_outbox';

    public $timestamps = false;

    protected $fillable = ['user_id', 'template', 'payload', 'status', 'attempts', 'last_error', 'next_try_at', 'sent_at'];

    protected function casts(): array
    {
        return [
            'payload' => 'array',
            'attempts' => 'integer',
            'next_try_at' => 'datetime',
            'sent_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
