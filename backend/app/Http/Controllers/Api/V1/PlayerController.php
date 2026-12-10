<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\Games\LeaderboardService;
use App\Services\Games\PlayerStatsService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Page profil et classement. */
final class PlayerController extends Controller
{
    public function stats(Request $request, PlayerStatsService $stats): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        return response()->json($stats->forUser($user));
    }

    public function leaderboard(Request $request, LeaderboardService $leaderboard): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();

        return response()->json($leaderboard->top(20, $user));
    }
}
