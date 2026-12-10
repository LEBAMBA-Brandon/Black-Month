<?php

namespace App\Services\Games;

use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Classement (section 5.4) : somme des meilleurs scores de chaque jeu.
 * Égalité : celui qui a atteint ce total en premier passe devant.
 * Une seule requête SQL, sans N+1.
 */
final class LeaderboardService
{
    private const RANKED = <<<'SQL'
        WITH best AS (
            SELECT DISTINCT ON (s.user_id, s.game_id) s.user_id, s.score, s.finished_at
            FROM game_sessions s
            WHERE s.finished_at IS NOT NULL
            ORDER BY s.user_id, s.game_id, s.score DESC, s.finished_at ASC
        ), totals AS (
            SELECT user_id, SUM(score)::int AS total, MAX(finished_at) AS reached_at
            FROM best GROUP BY user_id
        )
        SELECT t.user_id, t.total, u.first_name, u.last_name, u.display_name,
               ROW_NUMBER() OVER (ORDER BY t.total DESC, t.reached_at ASC)::int AS rank
        FROM totals t JOIN users u ON u.id = t.user_id
        WHERE u.status = 'verified' AND u.role = 'participant'
        SQL;

    /** @return array{entries: list<array<string, mixed>>, me: array<string, mixed>|null, players: int} */
    public function top(int $limit, ?User $me = null): array
    {
        $rows = DB::select('SELECT * FROM ('.self::RANKED.') r ORDER BY rank LIMIT ?', [$limit]);
        $mine = $me === null ? null : DB::selectOne('SELECT * FROM ('.self::RANKED.') r WHERE user_id = ?', [$me->id]);
        $players = (int) (DB::selectOne('SELECT COUNT(*) AS n FROM ('.self::RANKED.') r')->n ?? 0);

        return [
            'entries' => array_map(fn (object $row): array => $this->entry($row, $me), $rows),
            'me' => $mine === null ? null : $this->entry($mine, $me),
            'players' => $players,
        ];
    }

    public function rankOf(User $user): ?int
    {
        $row = DB::selectOne('SELECT rank FROM ('.self::RANKED.') r WHERE user_id = ?', [$user->id]);

        return $row === null ? null : (int) $row->rank;
    }

    /** @return array<string, mixed> */
    private function entry(object $row, ?User $me): array
    {
        $name = $row->display_name ?: trim($row->first_name.' '.mb_substr((string) $row->last_name, 0, 1).'.');

        return [
            'rank' => (int) $row->rank,
            'name' => $name,
            'score' => (int) $row->total,
            'is_me' => $me !== null && $row->user_id === $me->id,
        ];
    }
}
