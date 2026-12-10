<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\EventStatusController;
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
});
