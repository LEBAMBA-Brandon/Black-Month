<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\EmailOnlyRequest;
use App\Http\Requests\Api\V1\RegisterRequest;
use App\Http\Requests\Api\V1\VerifyEmailRequest;
use App\Services\Auth\JwtService;
use App\Services\Auth\RefreshTokenService;
use App\Services\Registration\RegistrationService;
use Illuminate\Http\JsonResponse;

/** Inscription : contrat décrit dans frontend/docs/api/inscription.md. */
class RegistrationController extends Controller
{
    public function __construct(private readonly RegistrationService $registration) {}

    /** POST /auth/register : toujours 202 avec un message neutre (F-09). */
    public function register(RegisterRequest $request): JsonResponse
    {
        $cooldown = $this->registration->register($request->validated(), $request->ip());

        return response()->json([
            'message' => __(RegistrationService::NEUTRAL_MESSAGE),
            'resend_available_in' => $cooldown,
        ], 202);
    }

    /** POST /auth/resend-code */
    public function resend(EmailOnlyRequest $request): JsonResponse
    {
        $cooldown = $this->registration->resendCode($request->validated('email'));

        return response()->json([
            'message' => __(RegistrationService::NEUTRAL_RESEND_MESSAGE),
            'resend_available_in' => $cooldown,
        ], 202);
    }

    /** POST /auth/verify-email : place attribuée + session, ou liste d'attente. */
    public function verify(VerifyEmailRequest $request, JwtService $jwt, RefreshTokenService $refresh): JsonResponse
    {
        $result = $this->registration->verify(
            $request->validated('email'),
            $request->validated('code'),
            $request->boolean('join_waitlist'),
        );

        if (! $result->isVerified()) {
            return response()->json([
                'status' => 'waitlisted',
                'waitlist_position' => $result->waitlistPosition,
            ]);
        }

        return response()
            ->json([
                'status' => 'verified',
                'access_token' => $jwt->issue($result->user),
                'token_type' => 'bearer',
                'expires_in' => $jwt->ttl(),
            ])
            ->withCookie($refresh->issue($result->user));
    }
}
