<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Plateforme bilingue : anglais par défaut, français si le client le
 * demande (en-tête Accept-Language envoyé par l'appli selon la langue
 * choisie). Les traductions sont dans lang/fr.json.
 */
final class SetLocaleFromHeader
{
    public const SUPPORTED = ['en', 'fr'];

    public function handle(Request $request, Closure $next): Response
    {
        $locale = $request->getPreferredLanguage(self::SUPPORTED) ?? 'en';
        app()->setLocale(in_array($locale, self::SUPPORTED, true) ? $locale : 'en');

        $response = $next($request);
        $response->headers->set('Content-Language', app()->getLocale());
        $response->setVary('Accept-Language', false);

        return $response;
    }
}
