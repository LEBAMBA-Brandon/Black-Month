<?php

namespace Tests\Feature\Event;

use App\Models\User;
use App\Services\Event\SeatAllocator;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/** Règle critique n° 1 : jamais deux personnes sur la même place (section 5.1). */
class SeatAllocatorTest extends TestCase
{
    private function participant(string $email): User
    {
        $this->register($email)->assertStatus(202);

        return $this->userByEmail($email);
    }

    public function test_une_place_verrouillee_est_sautee_par_une_requete_concurrente(): void
    {
        $user = $this->participant('a@example.com');

        // Connexion A (celle du test) : prend la place 1 et garde le verrou
        // jusqu'à la fin de la transaction.
        $this->assertSame(1, app(SeatAllocator::class)->allocate($user));

        // Connexion B, totalement séparée : la même requête saute la ligne
        // verrouillée au lieu d'attendre ou de la prendre.
        config(['database.connections.pgsql_concurrent' => config('database.connections.pgsql')]);
        $other = DB::connection('pgsql_concurrent');
        $other->beginTransaction();
        try {
            $seen = $other->selectOne('SELECT id FROM seats WHERE user_id IS NULL ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED');
            $this->assertSame(2, (int) $seen->id);
        } finally {
            $other->rollBack();
            DB::purge('pgsql_concurrent');
        }
    }

    public function test_complet_renvoie_null_et_un_utilisateur_garde_sa_place(): void
    {
        DB::table('seats')->where('id', '>', 2)->delete();
        $allocator = app(SeatAllocator::class);
        $a = $this->participant('a@example.com');
        $b = $this->participant('b@example.com');
        $c = $this->participant('c@example.com');

        DB::transaction(function () use ($allocator, $a, $b, $c): void {
            $this->assertSame(1, $allocator->allocate($a));
            $this->assertSame(1, $allocator->allocate($a), 'même utilisateur, même place');
            $this->assertSame(2, $allocator->allocate($b));
            $this->assertNull($allocator->allocate($c));
        });
        $this->assertSame(0, $allocator->remaining());
    }

    public function test_hors_transaction_refuse(): void
    {
        $this->expectException(\LogicException::class);

        // RefreshDatabase ouvre une transaction : on la referme pour ce test.
        DB::rollBack();
        try {
            app(SeatAllocator::class)->allocate(new User);
        } finally {
            DB::beginTransaction();
        }
    }
}
