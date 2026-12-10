<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\AnswerRequest;
use App\Models\User;
use App\Services\Games\GameService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

/** Jeux Quiz et QCM (sections 5.3 et 5.4). Fermés hors de l'événement (403 GAMES_NOT_OPEN). */
final class GameController extends Controller
{
    public function __construct(private readonly GameService $games) {}

    public function index(Request $request): JsonResponse
    {
        return response()->json(['data' => $this->games->catalog($this->user($request))]);
    }

    public function start(Request $request, string $code): JsonResponse
    {
        return response()->json($this->games->start($this->user($request), $code), 201);
    }

    public function ready(Request $request, string $session): Response
    {
        $this->games->ready($this->user($request), $session);

        return response()->noContent();
    }

    public function answer(AnswerRequest $request, string $session): JsonResponse
    {
        /** @var array{question_id: string, choice_id?: string|null} $data */
        $data = $request->validated();

        return response()->json($this->games->answer(
            $this->user($request),
            $session,
            $data['question_id'],
            $data['choice_id'] ?? null,
        ));
    }

    public function finish(Request $request, string $session): JsonResponse
    {
        return response()->json($this->games->finish($this->user($request), $session));
    }

    private function user(Request $request): User
    {
        /** @var User $user */
        $user = $request->user();

        return $user;
    }
}
