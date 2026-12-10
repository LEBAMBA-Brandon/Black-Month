<?php

namespace App\Http\Controllers\Api\V1;

use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\LoginRequest;
use App\Http\Resources\MeResource;
use App\Models\User;
use App\Services\Auth\JwtService;
use App\Services\Auth\LoginService;
use App\Services\Auth\RefreshTokenService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

/** Connexion, rafraîchissement, déconnexion et profil. */
class AuthController extends Controller
{
    public function __construct(
        private readonly JwtService $jwt,
        private readonly RefreshTokenService $refresh,
    ) {}

    /** POST /auth/login : jeton d'accès + cookie de rafraîchissement. */
    public function login(LoginRequest $request, LoginService $login): JsonResponse
    {
        $user = $login->attempt($request->validated('email'), $request->validated('password'), $request->ip());

        return $this->tokenResponse($user)->withCookie($this->refresh->issue($user));
    }

    /** POST /auth/refresh : rotation du cookie, nouveau jeton d'accès. */
    public function refresh(Request $request): JsonResponse
    {
        try {
            [$user, $cookie] = $this->refresh->rotate($request->cookie($this->refresh->cookieName()));
        } catch (ApiException $e) {
            // Cookie invalide : on l'efface pour que le navigateur arrête de l'envoyer.
            return $e->render()->withCookie($this->refresh->forgetCookie());
        }

        return $this->tokenResponse($user)->withCookie($cookie);
    }

    /** POST /auth/logout : invalide la famille de jetons, efface le cookie. */
    public function logout(Request $request): Response
    {
        $this->refresh->revoke($request->cookie($this->refresh->cookieName()));

        return response()->noContent()->withCookie($this->refresh->forgetCookie());
    }

    /** GET /me */
    public function me(Request $request): MeResource
    {
        /** @var User $user */
        $user = $request->user();

        return new MeResource($user);
    }

    private function tokenResponse(User $user): JsonResponse
    {
        return response()->json([
            'access_token' => $this->jwt->issue($user),
            'token_type' => 'bearer',
            'expires_in' => $this->jwt->ttl(),
        ])->header('Cache-Control', 'no-store');
    }
}
