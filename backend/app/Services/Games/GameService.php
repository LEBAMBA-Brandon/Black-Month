<?php

namespace App\Services\Games;

use App\Exceptions\ApiException;
use App\Models\Game;
use App\Models\GameQuestion;
use App\Models\GameSession;
use App\Models\User;
use App\Services\Event\EventStatusService;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Parties de Quiz et de QCM (sections 5.3 et 5.4).
 *
 * - Le score est TOUJOURS calculé ici, jamais envoyé par le client.
 * - Le temps de réponse est mesuré par le serveur : de « question prête »
 *   (POST .../ready) à la réponse.
 * - La bonne réponse n'est révélée qu'après la réponse du joueur.
 *
 * Barème : 100 points par bonne réponse, jusqu'à +50 selon la rapidité,
 * +10 par bonne réponse d'affilée (plafonné à +50). 0 si faux ou trop tard.
 */
final class GameService
{
    /** Délai réseau toléré au-delà du chrono affiché. */
    private const GRACE_MS = 1500;

    public function __construct(
        private readonly EventStatusService $event,
        private readonly LeaderboardService $leaderboard,
    ) {}

    /** @return list<array<string, mixed>> */
    public function catalog(User $user): array
    {
        $this->ensureOpen();
        $stats = DB::table('game_sessions')
            ->where('user_id', $user->id)
            ->whereNotNull('finished_at')
            ->groupBy('game_id')
            ->selectRaw('game_id, MAX(score) AS best_score, COUNT(*) AS plays, MAX(best_streak) AS best_streak')
            ->get()
            ->keyBy('game_id');

        return Game::query()->where('status', 'active')->orderBy('position')->get()
            ->map(fn (Game $game): array => [
                'code' => $game->code,
                'title' => ['en' => $game->title_en, 'fr' => $game->title_fr],
                'description' => ['en' => $game->description_en, 'fr' => $game->description_fr],
                'seconds_per_question' => $game->seconds_per_question,
                'questions_per_session' => $game->questions_per_session,
                'best_score' => (int) ($stats[$game->id]->best_score ?? 0),
                'plays' => (int) ($stats[$game->id]->plays ?? 0),
                'best_streak' => (int) ($stats[$game->id]->best_streak ?? 0),
            ])
            ->values()
            ->all();
    }

    /** Nouvelle partie : questions tirées au sort, sans les réponses. */
    public function start(User $user, string $code): array
    {
        $this->ensureOpen();
        /** @var Game|null $game */
        $game = Game::query()->where('code', $code)->where('status', 'active')->first();
        if ($game === null) {
            throw ApiException::notFound(__('This game does not exist.'));
        }

        /** @var Collection<int, GameQuestion> $questions */
        $questions = GameQuestion::query()->where('game_id', $game->id)->inRandomOrder()->limit($game->questions_per_session)->get();
        if ($questions->isEmpty()) {
            throw ApiException::notFound(__('This game has no questions yet.'));
        }

        $session = GameSession::query()->create([
            'user_id' => $user->id,
            'game_id' => $game->id,
            'question_ids' => $questions->pluck('id')->all(),
            'started_at' => now(),
            'last_event_at' => now(),
        ]);

        return [
            'session_id' => $session->id,
            'game' => $game->code,
            'seconds_per_question' => $game->seconds_per_question,
            'questions' => $questions->map(fn (GameQuestion $q): array => [
                'id' => $q->id,
                'prompt' => ['en' => $q->prompt_en, 'fr' => $q->prompt_fr],
                'choices' => array_map(
                    fn (array $c): array => ['id' => $c['id'], 'label' => ['en' => $c['en'], 'fr' => $c['fr']]],
                    $q->choices,
                ),
            ])->values()->all(),
        ];
    }

    /** La question suivante est affichée : le chrono serveur démarre. */
    public function ready(User $user, string $sessionId): void
    {
        $session = $this->ownedSession($user, $sessionId);
        if ($session->finished_at === null) {
            $session->forceFill(['last_event_at' => now()])->save();
        }
    }

    /** @return array<string, mixed> */
    public function answer(User $user, string $sessionId, string $questionId, ?string $choiceId): array
    {
        $this->ensureOpen();

        return DB::transaction(function () use ($user, $sessionId, $questionId, $choiceId): array {
            $session = $this->ownedSession($user, $sessionId, lock: true);
            if ($session->finished_at !== null) {
                throw new ApiException(409, 'SESSION_FINISHED', __('This game is already over.'));
            }
            $expected = $session->question_ids[$session->answered_count] ?? null;
            if ($expected !== $questionId) {
                throw new ApiException(409, 'ALREADY_ANSWERED', __('This question has already been answered.'));
            }

            /** @var GameQuestion $question */
            $question = GameQuestion::query()->findOrFail($questionId);
            /** @var Game $game */
            $game = Game::query()->findOrFail($session->game_id);

            $limitMs = $game->seconds_per_question * 1000;
            $elapsedMs = max(0, (int) $session->last_event_at->diffInMilliseconds(now()));
            $timedOut = $choiceId === null || $elapsedMs > $limitMs + self::GRACE_MS;
            $correct = ! $timedOut && hash_equals($question->answer_id, $choiceId);

            $streak = $correct ? $session->streak + 1 : 0;
            $points = 0;
            if ($correct) {
                $remaining = max(0, $limitMs - $elapsedMs) / $limitMs;
                $points = $question->points + (int) round($question->points * 0.5 * $remaining) + min(50, 10 * ($streak - 1));
            }

            DB::table('game_answers')->insert([
                'session_id' => $session->id,
                'question_id' => $question->id,
                'choice_id' => $timedOut ? null : $choiceId,
                'is_correct' => $correct,
                'points' => $points,
                'time_ms' => min($elapsedMs, $limitMs),
                'answered_at' => now(),
            ]);
            $session->forceFill([
                'score' => $session->score + $points,
                'correct_count' => $session->correct_count + ($correct ? 1 : 0),
                'answered_count' => $session->answered_count + 1,
                'streak' => $streak,
                'best_streak' => max($session->best_streak, $streak),
                'last_event_at' => now(),
            ])->save();

            return [
                'correct' => $correct,
                'timed_out' => $timedOut,
                'correct_choice_id' => $question->answer_id,
                'explanation' => ['en' => $question->explanation_en, 'fr' => $question->explanation_fr],
                'points' => $points,
                'score' => $session->score,
                'streak' => $streak,
                'answered' => $session->answered_count,
                'total' => count($session->question_ids),
            ];
        });
    }

    /** Fin de partie (toutes les questions, ou abandon) : bilan et classement. */
    public function finish(User $user, string $sessionId): array
    {
        $result = DB::transaction(function () use ($user, $sessionId): array {
            $session = $this->ownedSession($user, $sessionId, lock: true);
            $previousBest = (int) GameSession::query()
                ->where('user_id', $user->id)
                ->where('game_id', $session->game_id)
                ->where('id', '<>', $session->id)
                ->whereNotNull('finished_at')
                ->max('score');

            if ($session->finished_at === null) {
                // Temps de jeu réel : somme des temps de réponse mesurés.
                $played = (int) DB::table('game_answers')->where('session_id', $session->id)->sum('time_ms');
                $session->forceFill(['finished_at' => now(), 'duration_ms' => $played])->save();
            }

            return [$session, $previousBest];
        });
        /** @var GameSession $session */
        [$session, $previousBest] = $result;

        return [
            'session_id' => $session->id,
            'score' => $session->score,
            'correct' => $session->correct_count,
            'answered' => $session->answered_count,
            'total' => count($session->question_ids),
            'best_streak' => $session->best_streak,
            'duration_ms' => (int) $session->duration_ms,
            'previous_best' => $previousBest,
            'is_new_best' => $session->score > $previousBest,
            'rank' => $this->leaderboard->rankOf($user),
        ];
    }

    private function ownedSession(User $user, string $sessionId, bool $lock = false): GameSession
    {
        $query = GameSession::query()->whereKey($sessionId)->where('user_id', $user->id);
        /** @var GameSession|null $session */
        $session = ($lock ? $query->lockForUpdate() : $query)->first();
        if ($session === null) {
            // Un joueur ne voit jamais la partie d'un autre (section 10.3).
            throw ApiException::notFound(__('Game not found.'));
        }

        return $session;
    }

    private function ensureOpen(): void
    {
        if ($this->event->state() !== 'open') {
            throw new ApiException(403, 'GAMES_NOT_OPEN', __('The games are not open yet.'));
        }
    }
}
