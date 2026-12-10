<?php

namespace App\Http\Middleware;

use App\Exceptions\ApiException;
use App\Models\User;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Contrôle des rôles (section 10.3), toujours côté serveur :
 * `->middleware('role:super_admin,editor')`.
 *
 * Note pédagogique : c'est le même principe qu'un middleware Laravel
 * classique ; côté NestJS, ce serait un Guard avec un décorateur @Roles().
 */
final class EnsureRole
{
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = $request->user();
        if (! $user instanceof User || ! in_array($user->role, $roles, true)) {
            throw ApiException::forbidden(__('This area is reserved for the organisers.'));
        }

        return $next($request);
    }
}
