<?php

namespace App\Services\Admin;

use App\Models\EventSetting;
use App\Models\User;
use App\Services\AuditLogger;
use App\Services\Event\EventStatusService;
use App\Support\EmailCipher;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/** Tableau de bord et pilotage de l'événement (section 4.8). */
final class AdminService
{
    public function __construct(
        private readonly EventStatusService $event,
        private readonly AuditLogger $audit,
        private readonly EmailCipher $cipher,
    ) {}

    /** @return array<string, mixed> */
    public function dashboard(): array
    {
        $settings = EventSetting::current();
        $byStatus = DB::table('users')->where('role', 'participant')
            ->groupBy('status')->selectRaw('status, COUNT(*) AS n')->pluck('n', 'status');
        $sessions = DB::table('game_sessions')->whereNotNull('finished_at')
            ->selectRaw('COUNT(*) AS n, COUNT(DISTINCT user_id) AS players, COALESCE(ROUND(AVG(score)), 0) AS avg_score, COALESCE(SUM(duration_ms), 0) AS play_time')
            ->first();
        $answers = DB::table('game_answers')->selectRaw('COUNT(*) AS n, COALESCE(SUM(CASE WHEN is_correct THEN 1 ELSE 0 END), 0) AS correct')->first();

        $perGame = DB::table('games as g')
            ->leftJoin('game_sessions as s', function ($join): void {
                $join->on('s.game_id', '=', 'g.id')->whereNotNull('s.finished_at');
            })
            ->groupBy('g.id', 'g.code', 'g.title_en', 'g.title_fr', 'g.position')
            ->orderBy('g.position')
            ->selectRaw('g.code, g.title_en, g.title_fr, COUNT(s.id) AS plays, COALESCE(MAX(s.score), 0) AS best_score, COALESCE(ROUND(AVG(s.score)), 0) AS avg_score')
            ->get()
            ->map(fn (object $g): array => [
                'code' => $g->code,
                'title' => ['en' => $g->title_en, 'fr' => $g->title_fr],
                'plays' => (int) $g->plays,
                'best_score' => (int) $g->best_score,
                'average_score' => (int) $g->avg_score,
            ])->values();

        // Questions les plus difficiles (au moins 1 réponse).
        $hardest = DB::table('game_questions as q')
            ->join('game_answers as a', 'a.question_id', '=', 'q.id')
            ->groupBy('q.id', 'q.prompt_en', 'q.prompt_fr')
            ->selectRaw('q.prompt_en, q.prompt_fr, COUNT(*) AS answers, ROUND(100.0 * SUM(CASE WHEN a.is_correct THEN 1 ELSE 0 END) / COUNT(*)) AS success_rate')
            ->orderBy('success_rate')
            ->limit(5)
            ->get()
            ->map(fn (object $q): array => [
                'prompt' => ['en' => $q->prompt_en, 'fr' => $q->prompt_fr],
                'answers' => (int) $q->answers,
                'success_rate' => (int) $q->success_rate,
            ])->values();

        // Inscriptions vérifiées sur les 7 derniers jours (mini graphique).
        $since = now()->subDays(6)->startOfDay();
        $daily = DB::table('users')->where('role', 'participant')->whereNotNull('verified_at')->where('verified_at', '>=', $since)
            ->groupByRaw("date_trunc('day', verified_at)")
            ->selectRaw("to_char(date_trunc('day', verified_at), 'YYYY-MM-DD') AS day, COUNT(*) AS n")
            ->pluck('n', 'day');
        $registrations = [];
        for ($d = 0; $d < 7; $d++) {
            $day = $since->copy()->addDays($d)->format('Y-m-d');
            $registrations[] = ['day' => $day, 'count' => (int) ($daily[$day] ?? 0)];
        }

        $answered = (int) $answers->n;

        return [
            'event' => $this->event->snapshot() + [
                'name' => $settings->name,
                'venue' => $settings->venue,
                'capacity' => $settings->capacity,
                'manual_state' => $settings->manual_state,
            ],
            'participants' => [
                'verified' => (int) ($byStatus['verified'] ?? 0),
                'pending' => (int) ($byStatus['pending'] ?? 0),
                'waitlisted' => (int) ($byStatus['waitlisted'] ?? 0),
                'disabled' => (int) ($byStatus['disabled'] ?? 0),
            ],
            'games' => [
                'sessions' => (int) $sessions->n,
                'players' => (int) $sessions->players,
                'average_score' => (int) $sessions->avg_score,
                'play_time_ms' => (int) $sessions->play_time,
                'answers' => $answered,
                'accuracy' => $answered === 0 ? 0 : (int) round(100 * (int) $answers->correct / $answered),
                'per_game' => $perGame->all(),
                'hardest_questions' => $hardest->all(),
            ],
            'registrations_last_7_days' => $registrations,
        ];
    }

    /**
     * Liste paginée, emails masqués, une seule requête (pas de N+1).
     *
     * @return array<string, mixed>
     */
    public function participants(?string $query, ?string $status, int $page, int $perPage = 20): array
    {
        $scores = DB::table('game_sessions')->whereNotNull('finished_at')
            ->groupBy('user_id')->selectRaw('user_id, COUNT(*) AS plays, MAX(score) AS best_score, SUM(duration_ms) AS play_time_ms');

        $builder = DB::table('users as u')
            ->leftJoin('seats as s', 's.user_id', '=', 'u.id')
            ->leftJoin('tickets as t', function ($join): void {
                $join->on('t.user_id', '=', 'u.id')->where('t.status', '<>', 'revoked');
            })
            ->leftJoinSub($scores, 'g', 'g.user_id', '=', 'u.id')
            ->where('u.role', 'participant');

        if ($status !== null && in_array($status, ['pending', 'verified', 'waitlisted', 'disabled'], true)) {
            $builder->where('u.status', $status);
        }
        $q = trim((string) $query);
        if ($q !== '') {
            $builder->where(function ($w) use ($q): void {
                // Recherche par email exact via l'empreinte (l'email n'est jamais en clair).
                $w->where('u.email_hash', $this->cipher->hash($q))
                    ->orWhere('u.first_name', 'ilike', '%'.addcslashes($q, '%_\\').'%')
                    ->orWhere('u.last_name', 'ilike', '%'.addcslashes($q, '%_\\').'%')
                    ->orWhere('t.number', 'ilike', '%'.addcslashes($q, '%_\\').'%');
            });
        }

        $total = (clone $builder)->count();
        $rows = $builder
            ->orderByDesc('u.created_at')
            ->offset(($page - 1) * $perPage)
            ->limit($perPage)
            ->get([
                'u.id', 'u.first_name', 'u.last_name', 'u.email_masked', 'u.status', 'u.age_group',
                'u.organization', 'u.created_at', 'u.verified_at', 's.id as seat', 't.number as ticket_number',
                'g.plays', 'g.best_score', 'g.play_time_ms',
            ]);

        return [
            'data' => $rows->map(fn (object $r): array => [
                'id' => $r->id,
                'first_name' => $r->first_name,
                'last_name' => $r->last_name,
                'email_masked' => $r->email_masked,
                'status' => $r->status,
                'age_group' => $r->age_group,
                'organization' => $r->organization,
                'seat' => $r->seat === null ? null : (int) $r->seat,
                'ticket_number' => $r->ticket_number,
                'plays' => (int) ($r->plays ?? 0),
                'best_score' => (int) ($r->best_score ?? 0),
                'play_time_ms' => (int) ($r->play_time_ms ?? 0),
                'registered_at' => Carbon::parse((string) $r->created_at)->utc()->format('Y-m-d\TH:i:s\Z'),
            ])->values()->all(),
            'meta' => ['page' => $page, 'per_page' => $perPage, 'total' => $total, 'last_page' => max(1, (int) ceil($total / $perPage))],
        ];
    }

    /** @param array{registration_open?: bool, manual_state?: string|null, opens_at?: string, closes_at?: string} $changes */
    public function updateEvent(User $actor, array $changes, ?string $ip): void
    {
        $settings = EventSetting::current();
        $update = ['updated_at' => now()];
        if (array_key_exists('registration_open', $changes)) {
            $update['registration_open'] = (bool) $changes['registration_open'];
        }
        if (array_key_exists('manual_state', $changes)) {
            $update['manual_state'] = $changes['manual_state'];
        }
        foreach (['opens_at', 'closes_at'] as $field) {
            if (isset($changes[$field])) {
                $update[$field] = Carbon::parse($changes[$field])->utc();
            }
        }
        $settings->forceFill($update)->save();
        $this->audit->record('event.update', $actor, null, array_map(
            fn (mixed $v): mixed => $v instanceof Carbon ? $v->toIso8601String() : $v,
            array_diff_key($update, ['updated_at' => true]),
        ), $ip);
    }

    /** Simulation : l'événement commence dans $minutes minutes et dure $duration minutes. */
    public function startDemo(?User $actor, int $minutes, int $duration = 120, ?string $ip = null): void
    {
        $opens = now()->addMinutes($minutes)->startOfMinute()->addMinute();
        if ($minutes === 0) {
            $opens = now();
        }
        EventSetting::current()->forceFill([
            'opens_at' => $opens,
            'closes_at' => $opens->copy()->addMinutes($duration),
            'manual_state' => null,
            'registration_open' => true,
            'updated_at' => now(),
        ])->save();
        $this->audit->record('event.demo', $actor, null, ['minutes' => $minutes, 'duration' => $duration], $ip);
    }
}
