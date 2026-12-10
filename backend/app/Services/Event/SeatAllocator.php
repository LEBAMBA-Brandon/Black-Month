<?php

namespace App\Services\Event;

use App\Models\Seat;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use LogicException;

/**
 * Attribution des places : règle critique n° 1 (section 5.1).
 *
 *   SELECT id FROM seats WHERE user_id IS NULL ORDER BY id LIMIT 1
 *   FOR UPDATE SKIP LOCKED;  puis UPDATE.
 *
 * Deux requêtes simultanées ne peuvent pas prendre la même place : la
 * seconde « saute » la ligne verrouillée et prend la suivante, ou ne trouve
 * rien et reçoit un refus. La contrainte UNIQUE (user_id) empêche qu'un
 * utilisateur occupe deux places.
 */
final class SeatAllocator
{
    /** Numéro de la place attribuée, ou null si c'est complet. */
    public function allocate(User $user): ?int
    {
        if (DB::transactionLevel() === 0) {
            throw new LogicException('allocate() doit être appelé dans une transaction.');
        }

        $existing = Seat::query()->where('user_id', $user->id)->value('id');
        if ($existing !== null) {
            return (int) $existing;
        }

        $seatId = DB::table('seats')
            ->whereNull('user_id')
            ->orderBy('id')
            ->limit(1)
            ->lock('FOR UPDATE SKIP LOCKED')
            ->value('id');

        if ($seatId === null) {
            return null;
        }

        DB::table('seats')->where('id', $seatId)->update([
            'user_id' => $user->id,
            'assigned_at' => now(),
        ]);

        return (int) $seatId;
    }

    public function remaining(): int
    {
        return Seat::query()->whereNull('user_id')->count();
    }
}
