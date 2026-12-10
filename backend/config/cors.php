<?php

/*
| CORS de l'API.
|
| En production, l'appli et l'API partagent la même origine (Nginx sert le
| front et transmet /api) : aucune origine tierce n'est autorisée.
|
| En développement, `flutter run` sert l'appli sur un autre port que
| `php artisan serve` : listez ces origines dans BM_CORS_ORIGINS (séparées
| par des virgules). Les identifiants (cookie de rafraîchissement) sont
| acceptés, ce qui interdit le joker « * ».
*/

$origins = array_values(array_filter(array_map(
    'trim',
    explode(',', (string) env('BM_CORS_ORIGINS', '')),
)));

return [
    'paths' => ['api/*'],
    'allowed_methods' => ['GET', 'POST', 'PATCH', 'PUT', 'DELETE', 'OPTIONS'],
    'allowed_origins' => $origins,
    'allowed_origins_patterns' => [],
    'allowed_headers' => ['Accept', 'Accept-Language', 'Authorization', 'Content-Type', 'X-Requested-With'],
    'exposed_headers' => ['Content-Language', 'Retry-After'],
    'max_age' => 600,
    'supports_credentials' => true,
];
