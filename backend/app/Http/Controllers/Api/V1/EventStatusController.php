<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\Event\EventStatusService;
use Illuminate\Http\JsonResponse;

/** GET /event/status : relu toutes les 20 s par le front (F-05, F-16). */
class EventStatusController extends Controller
{
    public function __invoke(EventStatusService $status): JsonResponse
    {
        return response()->json($status->snapshot())->header('Cache-Control', 'no-store');
    }
}
