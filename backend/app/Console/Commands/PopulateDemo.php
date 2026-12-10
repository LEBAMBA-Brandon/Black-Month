<?php

namespace App\Console\Commands;

use App\Models\Game;
use App\Models\GameQuestion;
use App\Models\GameSession;
use App\Models\User;
use App\Services\Event\SeatAllocator;
use App\Services\Tickets\TicketService;
use App\Support\EmailCipher;
use Illuminate\Console\Attributes\AsCommand;
use Illuminate\Console\Command;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * Remplit la base de démonstration : joueurs fictifs (emails en
 *
 * @demo.invalid, jamais joignables), places, billets et parties, pour un
 * classement et un tableau de bord vivants pendant la présentation.
 * À NE PAS lancer en production.
 */
#[AsCommand(name: 'demo:populate')]
class PopulateDemo extends Command
{
    protected $signature = 'demo:populate {--players=24 : nombre de joueurs fictifs}';

    protected $description = 'Ajoute des joueurs et des parties fictifs (démonstration uniquement).';

    private const FIRST = ['Amara', 'Kofi', 'Nadia', 'Yann', 'Fatou', 'Olivier', 'Grace', 'Malik', 'Inès', 'Samuel', 'Aïcha', 'Léo', 'Chloé', 'Ibrahim', 'Zoé', 'Noah', 'Maya', 'Elias', 'Sarah', 'Jordan', 'Esther', 'Hugo', 'Lina', 'David'];

    private const LAST = ['Mba', 'Ndong', 'Obame', 'Moussavou', 'Nzé', 'Ondo', 'Mintsa', 'Bongo', 'Smith', 'Okafor', 'Mensah', 'Diallo', 'Taylor', 'Koumba', 'Essono', 'Brown'];

    public function handle(EmailCipher $cipher, SeatAllocator $seats, TicketService $tickets): int
    {
        if (app()->isProduction()) {
            $this->error('Commande de démonstration refusée en production.');

            return self::FAILURE;
        }
        $count = max(1, min(200, (int) $this->option('players')));
        $games = Game::query()->with('questions')->get();
        $hash = Hash::make(Str::random(32)); // comptes fictifs : connexion impossible

        for ($i = 1; $i <= $count; $i++) {
            $email = sprintf('player%03d@demo.invalid', $i);
            DB::transaction(function () use ($cipher, $seats, $tickets, $games, $email, $hash, $i): void {
                $user = User::query()->firstOrCreate(['email_hash' => $cipher->hash($email)], [
                    'email_encrypted' => $cipher->encrypt($email),
                    'email_masked' => EmailCipher::mask($email),
                    'password_hash' => $hash,
                    'first_name' => self::FIRST[($i - 1) % count(self::FIRST)],
                    'last_name' => self::LAST[($i * 7) % count(self::LAST)],
                    'age_group' => $i % 5 === 0 ? 'under_18' : 'adult',
                    'parental_consent' => $i % 5 === 0,
                    'status' => User::STATUS_VERIFIED,
                    'terms_version' => (string) config('blackmonth.registration.terms_version'),
                    'terms_accepted_at' => now(),
                    'verified_at' => now()->subDays($i % 7)->subHours($i),
                ]);
                if (! $user->wasRecentlyCreated) {
                    return;
                }
                $seat = $seats->allocate($user);
                if ($seat !== null) {
                    $tickets->issue($user, $seat);
                }
                foreach ($games as $game) {
                    $plays = random_int(0, 3);
                    for ($p = 0; $p < $plays; $p++) {
                        $this->fakeSession($user, $game);
                    }
                }
            });
        }
        $this->info("{$count} joueurs fictifs prêts.");

        return self::SUCCESS;
    }

    private function fakeSession(User $user, Game $game): void
    {
        /** @var Collection<int, GameQuestion> $questions */
        $questions = $game->questions->shuffle()->take($game->questions_per_session);
        $finished = now()->subMinutes(random_int(5, 600));
        $session = GameSession::query()->create([
            'user_id' => $user->id,
            'game_id' => $game->id,
            'question_ids' => $questions->pluck('id')->all(),
            'started_at' => $finished->copy()->subMinutes(3),
            'last_event_at' => $finished,
            'finished_at' => $finished,
        ]);
        $skill = random_int(35, 95);
        $score = $correct = $streak = $best = $duration = 0;
        foreach ($questions as $question) {
            $ok = random_int(1, 100) <= $skill;
            $time = random_int(1500, $game->seconds_per_question * 1000);
            $streak = $ok ? $streak + 1 : 0;
            $best = max($best, $streak);
            $points = $ok ? 100 + (int) round(50 * (1 - $time / ($game->seconds_per_question * 1000))) + min(50, 10 * ($streak - 1)) : 0;
            $choices = array_column($question->choices, 'id');
            DB::table('game_answers')->insert([
                'session_id' => $session->id,
                'question_id' => $question->id,
                'choice_id' => $ok ? $question->answer_id : $choices[array_rand($choices)],
                'is_correct' => $ok,
                'points' => $points,
                'time_ms' => $time,
                'answered_at' => $finished,
            ]);
            $score += $points;
            $correct += $ok ? 1 : 0;
            $duration += $time;
        }
        $session->forceFill([
            'score' => $score,
            'correct_count' => $correct,
            'answered_count' => $questions->count(),
            'best_streak' => $best,
            'duration_ms' => $duration,
        ])->save();
    }
}
