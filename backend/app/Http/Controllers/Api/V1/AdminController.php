<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Admin\DemoRequest;
use App\Http\Requests\Api\V1\Admin\UpdateEventRequest;
use App\Models\User;
use App\Services\Admin\AdminService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Back-office (section 4.8), réservé aux rôles editor et super_admin. */
final class AdminController extends Controller
{
    public function __construct(private readonly AdminService $admin) {}

    public function dashboard(): JsonResponse
    {
        return response()->json($this->admin->dashboard());
    }

    public function participants(Request $request): JsonResponse
    {
        $page = max(1, (int) $request->query('page', '1'));
        $query = $request->query('q');
        $status = $request->query('status');

        return response()->json($this->admin->participants(
            is_string($query) ? mb_substr($query, 0, 100) : null,
            is_string($status) ? $status : null,
            $page,
        ));
    }

    public function updateEvent(UpdateEventRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $this->admin->updateEvent($user, $request->validated(), $request->ip());

        return response()->json($this->admin->dashboard()['event']);
    }

    /** Simulation de la présentation : « l'événement commence dans N minutes ». */
    public function demo(DemoRequest $request): JsonResponse
    {
        /** @var User $user */
        $user = $request->user();
        $this->admin->startDemo($user, (int) $request->validated('minutes', 10), (int) $request->validated('duration', 120), $request->ip());

        return response()->json($this->admin->dashboard()['event']);
    }
}
