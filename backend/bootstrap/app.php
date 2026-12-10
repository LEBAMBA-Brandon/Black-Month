<?php

use App\Exceptions\ApiException;
use App\Exceptions\ErrorResponse;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
        apiPrefix: 'api/v1',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Derrière Nginx sur la même machine : l'IP réelle vient de X-Forwarded-For
        // (limites de requêtes par IP, section 10.3).
        $middleware->trustProxies(at: ['127.0.0.1', '::1']);
        // Le cookie de rafraîchissement est opaque et déjà haché en base : pas
        // de chiffrement Laravel par-dessus.
        $middleware->encryptCookies(except: ['bm_refresh']);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Format d'erreur unique pour toute l'API (section 8.1). L'appli
        // Flutter traduit ces codes avec une seule sealed class.
        $exceptions->render(function (Throwable $e, Request $request) {
            if (! $request->is('api/*')) {
                return null;
            }

            return match (true) {
                $e instanceof ApiException => $e->render(),
                // Réponse déjà construite (ex. limites de requêtes, déjà au bon format).
                $e instanceof HttpResponseException => $e->getResponse(),
                $e instanceof ValidationException => ErrorResponse::make(
                    422,
                    'VALIDATION_ERROR',
                    'Certains champs sont à corriger.',
                    array_map(fn (array $messages): string => (string) $messages[0], $e->errors()),
                ),
                $e instanceof ThrottleRequestsException => ErrorResponse::make(
                    429,
                    'RATE_LIMITED',
                    'Trop de tentatives. Réessayez dans '.($e->getHeaders()['Retry-After'] ?? 60).' secondes.',
                    headers: array_map('strval', $e->getHeaders()),
                ),
                $e instanceof AuthenticationException => ErrorResponse::make(401, 'UNAUTHENTICATED', 'Session expirée. Reconnectez-vous.'),
                $e instanceof ModelNotFoundException, $e instanceof NotFoundHttpException => ErrorResponse::make(404, 'NOT_FOUND', 'Ressource introuvable.'),
                $e instanceof HttpExceptionInterface && $e->getStatusCode() < 500 => ErrorResponse::make($e->getStatusCode(), 'BAD_REQUEST', 'Requête invalide.'),
                $e instanceof HttpExceptionInterface && $e->getStatusCode() === 503 => ErrorResponse::make(503, 'MAINTENANCE', 'Maintenance en cours. Réessayez dans quelques minutes.'),
                // Jamais de trace ni de détail technique côté client.
                default => ErrorResponse::make(500, 'SERVER_ERROR', 'Le serveur rencontre un souci. Rien n\'est perdu : réessayez dans un instant.'),
            };
        });

        // Les erreurs « attendues » ne polluent pas les journaux.
        $exceptions->dontReport([ApiException::class]);
    })->create();
