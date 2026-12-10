<?php

namespace App\Services\Games;

use App\Models\Game;
use App\Models\Ticket;
use App\Models\User;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/** Statistiques de la page profil : meilleurs scores, temps de jeu, historique. */
final class PlayerStatsService
{
    public function __construct(private readonly LeaderboardService $leaderboard) {}

    /** @return array<string, mixed> */
    public function forUser(User $user): array
    {
        $perGame = DB::table('game_sessions')
            ->where('user_id', $user->id)
            ->whereNotNull('finished_at')
            ->groupBy('game_id')
            ->selectRaw('game_id, MAX(score) AS best_score, COUNT(*) AS plays, ROUND(AVG(score)) AS average_score,
                SUM(duration_ms) AS play_time_ms, SUM(correct_count) AS correct, SUM(answered_count) AS answered,
                MAX(best_streak) AS best_streak')
            ->get()
            ->keyBy('game_id');

        $games = Game::query()->orderBy('position')->get()->map(function (Game $game) use ($perGame): array {
            $row = $perGame[$game->id] ?? null;

            return [
                'code' => $game->code,
                'title' => ['en' => $game->title_en, 'fr' => $game->title_fr],
                'best_score' => (int) ($row->best_score ?? 0),
                'average_score' => (int) ($row->average_score ?? 0),
                'plays' => (int) ($row->plays ?? 0),
                'play_time_ms' => (int) ($row->play_time_ms ?? 0),
                'correct' => (int) ($row->correct ?? 0),
                'answered' => (int) ($row->answered ?? 0),
                'best_streak' => (int) ($row->best_streak ?? 0),
            ];
        })->values();

        $recent = DB::table('game_sessions as s')
            ->join('games as g', 'g.id', '=', 's.game_id')
            ->where('s.user_id', $user->id)
            ->whereNotNull('s.finished_at')
            ->orderByDesc('s.finished_at')
            ->limit(10)
            ->get(['g.code', 's.score', 's.correct_count', 's.answered_count', 's.question_ids', 's.duration_ms', 's.best_streak', 's.finished_at'])
            ->map(fn (object $s): array => [
                'game' => $s->code,
                'score' => (int) $s->score,
                'correct' => (int) $s->correct_count,
                'total' => count(json_decode((string) $s->question_ids, true) ?: []),
                'duration_ms' => (int) $s->duration_ms,
                'best_streak' => (int) $s->best_streak,
                'finished_at' => $this->iso($s->finished_at),
            ])->values();

        $answered = (int) $games->sum('answered');
        $correct = (int) $games->sum('correct');
        /** @var Ticket|null $ticket */
        $ticket = Ticket::query()->where('user_id', $user->id)->where('status', '<>', 'revoked')->first();
        $leaderboard = $this->leaderboard->top(0, $user);

        return [
            'total_score' => (int) $games->sum('best_score'),
            'rank' => $leaderboard['me']['rank'] ?? null,
            'players' => $leaderboard['players'],
            'games_played' => (int) $games->sum('plays'),
            'play_time_ms' => (int) $games->sum('play_time_ms'),
            'correct' => $correct,
            'answered' => $answered,
            'accuracy' => $answered === 0 ? 0 : (int) round(100 * $correct / $answered),
            'best_streak' => (int) $games->max('best_streak'),
            'games' => $games->all(),
            'recent' => $recent->all(),
            'ticket_number' => $ticket?->number,
            'member_since' => $user->verified_at?->utc()->format('Y-m-d\TH:i:s\Z'),
        ];
    }

    private function iso(mixed $value): ?string
    {
        return $value === null ? null : Carbon::parse((string) $value)->utc()->format('Y-m-d\TH:i:s\Z');
    }
}
