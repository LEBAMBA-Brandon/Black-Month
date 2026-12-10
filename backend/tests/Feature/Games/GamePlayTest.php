<?php

namespace Tests\Feature\Games;

use App\Models\GameQuestion;
use App\Models\GameSession;
use App\Services\Admin\AdminService;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class GamePlayTest extends TestCase
{
    private function token(string $email = self::EMAIL): string
    {
        return (string) $this->registerAndVerify($email)->json('access_token');
    }

    private function openGames(): void
    {
        app(AdminService::class)->startDemo(null, 0);
    }

    /** @return array<string, mixed> */
    private function startQuiz(string $token, string $code = 'quiz'): array
    {
        return $this->withToken($token)->postJson("/api/v1/games/{$code}/sessions")->assertCreated()->json();
    }

    public function test_games_are_closed_before_the_event_opens(): void
    {
        $token = $this->token();
        app(AdminService::class)->startDemo(null, 10);

        $this->assertApiError($this->withToken($token)->getJson('/api/v1/games'), 403, 'GAMES_NOT_OPEN');
    }

    public function test_catalog_lists_both_games_in_both_languages(): void
    {
        $token = $this->token();
        $this->openGames();

        $response = $this->withToken($token)->getJson('/api/v1/games')->assertOk();
        $this->assertSame(['quiz', 'qcm'], array_column($response->json('data'), 'code'));
        $this->assertSame('Vrai ou Faux éclair', $response->json('data.0.title.fr'));
        $this->assertSame('Lightning True or False', $response->json('data.0.title.en'));
    }

    public function test_questions_never_leak_the_answer(): void
    {
        $token = $this->token();
        $this->openGames();

        $body = json_encode($this->startQuiz($token, 'qcm'));
        $this->assertStringNotContainsString('answer_id', (string) $body);
        $this->assertStringNotContainsString('explanation', (string) $body);
    }

    public function test_full_game_scores_on_the_server_and_tracks_best(): void
    {
        $token = $this->token();
        $this->openGames();
        $start = $this->startQuiz($token);
        $this->assertCount(10, $start['questions']);

        foreach ($start['questions'] as $i => $q) {
            $answer = GameQuestion::query()->findOrFail($q['id'])->answer_id;
            $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/ready")->assertNoContent();
            $result = $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/answers", [
                'question_id' => $q['id'],
                // Les 3 premières fausses, le reste juste.
                'choice_id' => $i < 3 ? ($answer === 'true' ? 'false' : 'true') : $answer,
            ])->assertOk();
            $this->assertSame($i >= 3, $result->json('correct'));
            $this->assertSame($answer, $result->json('correct_choice_id'));
        }

        $summary = $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/finish")->assertOk();
        $this->assertSame(7, $summary->json('correct'));
        $this->assertSame(7, $summary->json('best_streak'));
        $this->assertTrue($summary->json('is_new_best'));
        $this->assertSame(1, $summary->json('rank'));
        // 7 bonnes réponses : au moins 700 points, bonus de série en plus.
        $this->assertGreaterThan(700 + 10 + 20 + 30, $summary->json('score'));

        $stats = $this->withToken($token)->getJson('/api/v1/me/stats')->assertOk();
        $this->assertSame($summary->json('score'), $stats->json('games.0.best_score'));
        $this->assertSame(70, $stats->json('accuracy'));
        $this->assertSame(1, $stats->json('games_played'));
        $this->assertSame('BM-0001', $stats->json('ticket_number'));
    }

    public function test_answer_after_the_timer_scores_zero(): void
    {
        $token = $this->token();
        $this->openGames();
        $start = $this->startQuiz($token);
        $q = $start['questions'][0];
        $answer = GameQuestion::query()->findOrFail($q['id'])->answer_id;

        Carbon::setTestNow(now()->addSeconds(30));
        $result = $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/answers", [
            'question_id' => $q['id'], 'choice_id' => $answer,
        ])->assertOk();
        Carbon::setTestNow();

        $this->assertFalse($result->json('correct'));
        $this->assertTrue($result->json('timed_out'));
        $this->assertSame(0, $result->json('points'));
    }

    public function test_a_question_cannot_be_answered_twice(): void
    {
        $token = $this->token();
        $this->openGames();
        $start = $this->startQuiz($token);
        $payload = ['question_id' => $start['questions'][0]['id'], 'choice_id' => 'true'];

        $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/answers", $payload)->assertOk();
        $this->assertApiError(
            $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/answers", $payload),
            409,
            'ALREADY_ANSWERED',
        );
    }

    public function test_a_player_cannot_touch_another_players_game(): void
    {
        $owner = $this->token();
        $this->openGames();
        $start = $this->startQuiz($owner);
        $intruder = $this->token('autre@example.com');

        $this->assertApiError(
            $this->withToken($intruder)->postJson("/api/v1/game-sessions/{$start['session_id']}/finish"),
            404,
            'NOT_FOUND',
        );
        $this->assertNull(GameSession::query()->findOrFail($start['session_id'])->finished_at);
    }

    public function test_leaderboard_ranks_players_by_best_scores(): void
    {
        $first = $this->token();
        $second = $this->token('deux@example.com');
        $this->openGames();

        foreach ([[$first, 3], [$second, 1]] as [$token, $correct]) {
            $start = $this->startQuiz($token);
            foreach ($start['questions'] as $i => $q) {
                $answer = GameQuestion::query()->findOrFail($q['id'])->answer_id;
                $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/answers", [
                    'question_id' => $q['id'],
                    'choice_id' => $i < $correct ? $answer : ($answer === 'true' ? 'false' : 'true'),
                ]);
            }
            $this->withToken($token)->postJson("/api/v1/game-sessions/{$start['session_id']}/finish")->assertOk();
        }

        $board = $this->withToken($second)->getJson('/api/v1/leaderboard')->assertOk();
        $this->assertSame(2, $board->json('players'));
        $this->assertSame('Awa M.', $board->json('entries.0.name'));
        $this->assertSame(2, $board->json('me.rank'));
        $this->assertTrue($board->json('me.is_me'));
        $this->assertStringNotContainsString('@', (string) json_encode($board->json()));
    }
}
