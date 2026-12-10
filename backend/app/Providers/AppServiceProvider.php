<?php

namespace App\Providers;

use App\Exceptions\ApiException;
use App\Models\User;
use App\Services\Auth\JwtService;
use App\Services\Auth\RefreshTokenService;
use App\Services\Auth\TurnstileVerifier;
use App\Services\Tickets\TicketSigner;
use App\Support\EmailCipher;
use App\Support\SecretKey;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

/**
 * Note pédagogique : c'est l'équivalent des Bindings GetX / des providers
 * Riverpod. Chaque service reçoit ses clés ici, une seule fois ; le reste
 * du code les obtient par injection dans le constructeur.
 */
class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->singleton(EmailCipher::class, fn (): EmailCipher => new EmailCipher(
            SecretKey::decode(config('blackmonth.crypto.data_key'), 'BM_DATA_ENCRYPTION_KEY'),
            SecretKey::decode(config('blackmonth.crypto.email_hash_key'), 'BM_EMAIL_HASH_KEY'),
        ));

        $this->app->singleton(JwtService::class, fn (): JwtService => new JwtService(
            SecretKey::decode(config('blackmonth.jwt.secret'), 'BM_JWT_SECRET'),
            (int) config('blackmonth.jwt.ttl'),
            (string) config('blackmonth.jwt.issuer'),
        ));

        $this->app->singleton(RefreshTokenService::class, fn (): RefreshTokenService => new RefreshTokenService(
            (string) config('blackmonth.refresh.cookie'),
            (string) config('blackmonth.refresh.path'),
            (int) config('blackmonth.refresh.ttl_days'),
            (bool) config('blackmonth.refresh.secure'),
        ));

        $this->app->singleton(TicketSigner::class, fn (): TicketSigner => new TicketSigner(
            SecretKey::decode(config('blackmonth.crypto.ticket_key'), 'BM_TICKET_HMAC_KEY'),
        ));

        $this->app->singleton(TurnstileVerifier::class, fn (): TurnstileVerifier => new TurnstileVerifier(
            (string) config('blackmonth.turnstile.secret'),
            (string) config('blackmonth.turnstile.verify_url'),
        ));
    }

    public function boot(): void
    {
        // Garde « api » : jeton Bearer JWT, jamais de session.
        Auth::viaRequest('jwt', function (Request $request): ?User {
            $token = $request->bearerToken();
            if ($token === null) {
                return null;
            }
            $userId = app(JwtService::class)->userId($token);
            if ($userId === null) {
                return null;
            }
            /** @var User|null $user */
            $user = User::query()->find($userId);

            return $user !== null && $user->status !== User::STATUS_DISABLED ? $user : null;
        });

        $this->configureRateLimits();
    }

    /** Limites de la section 10.3. */
    private function configureRateLimits(): void
    {
        $tooMany = fn (Request $request, array $headers) => ApiException::rateLimited((int) ($headers['Retry-After'] ?? 60))->render();

        RateLimiter::for('register', fn (Request $request) => Limit::perHour((int) config('blackmonth.registration.register_per_ip_per_hour'))
            ->by('register:'.$request->ip())
            ->response($tooMany));

        RateLimiter::for('login', fn (Request $request) => Limit::perMinutes(15, (int) config('blackmonth.login.per_ip_per_15_min'))
            ->by('login:'.$request->ip())
            ->response($tooMany));

        // Les 5 essais par code sont gérés par le service ; ceci limite le
        // balayage de nombreux emails depuis une même IP.
        RateLimiter::for('verify', fn (Request $request) => Limit::perMinute(30)
            ->by('verify:'.$request->ip())
            ->response($tooMany));

        // Jeux : largement de quoi jouer vite, mais pas de quoi marteler l'API.
        RateLimiter::for('games', fn (Request $request) => Limit::perMinute(120)
            ->by('games:'.($request->user()?->getAuthIdentifier() ?? $request->ip()))
            ->response($tooMany));

        RateLimiter::for('refresh', fn (Request $request) => Limit::perMinute(30)
            ->by('refresh:'.$request->ip())
            ->response($tooMany));
    }
}
