<?php

namespace App\Services;

use App\Models\AuditLog;
use App\Models\User;

/** Écrit dans le journal d'audit, sans aucune donnée identifiante (section 10.5). */
final class AuditLogger
{
    /** @param array<string, scalar|null> $meta */
    public function record(string $action, ?User $actor, ?string $targetId = null, array $meta = [], ?string $ip = null): void
    {
        AuditLog::query()->create([
            'actor_id' => $actor?->id,
            'action' => $action,
            'target_id' => $targetId,
            'meta' => $meta,
            'ip_hash' => $ip === null ? null : hash_hmac('sha256', $ip, (string) config('app.key')),
        ]);
    }
}
