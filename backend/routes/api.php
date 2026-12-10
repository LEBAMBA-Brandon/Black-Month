<?php

use App\Http\Controllers\Api\V1\AdminController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\EventStatusController;
use App\Http\Controllers\Api\V1\GameController;
use App\Http\Controllers\Api\V1\PlayerController;
use App\Http\Controllers\Api\V1\RegistrationController;
use Illuminate\Support\Facades\Route;

/*
| Toutes les routes sont préfixées par /api/v1 (bootstrap/app.php).
| Contrat : section 8.2 du cahier des charges.
*/

Route::get('/event/status', EventStatusController::class);

Route::prefix('auth')->group(function (): void {
    Route::post('/register', [RegistrationController::class, 'register'])->middleware('throttle:register');
    Route::post('/verify-email', [RegistrationController::class, 'verify'])->middleware('throttle:verify');
    Route::post('/resend-code', [RegistrationController::class, 'resend']);
    Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:login');
    Route::post('/refresh', [AuthController::class, 'refresh'])->middleware('throttle:refresh');
    Route::post('/logout', [AuthController::class, 'logout']);
});

Route::middleware('auth:api')->group(function (): void {
    Route::get('/me', [AuthController::class, 'me']);
    Route::get('/me/stats', [PlayerController::class, 'stats']);
    Route::get('/leaderboard', [PlayerController::class, 'leaderboard']);

    Route::middleware('throttle:games')->group(function (): void {
        Route::get('/games', [GameController::class, 'index']);
        Route::post('/games/{code}/sessions', [GameController::class, 'start'])->where('code', '[a-z]{2,16}');
        Route::post('/game-sessions/{session}/ready', [GameController::class, 'ready'])->whereUuid('session');
        Route::post('/game-sessions/{session}/answers', [GameController::class, 'answer'])->whereUuid('session');
        Route::post('/game-sessions/{session}/finish', [GameController::class, 'finish'])->whereUuid('session');
    });

    Route::prefix('admin')->middleware('role:super_admin,editor')->group(function (): void {
        Route::get('/dashboard', [AdminController::class, 'dashboard']);
        Route::get('/participants', [AdminController::class, 'participants']);
        Route::patch('/event', [AdminController::class, 'updateEvent']);
        Route::post('/event/demo', [AdminController::class, 'demo']);
    });
});
