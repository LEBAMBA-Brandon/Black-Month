# Black Month Science — API (Laravel 13)

API REST du cahier des charges (sections 5, 7, 8 et 10), consommée par l'appli
Flutter de `../frontend`. Toutes les routes sont sous `/api/v1`, en JSON
`snake_case`, avec un format d'erreur unique :
`{ "error": { "code", "message", "fields" } }`.

## Écarts assumés avec le cahier des charges

Le cahier prévoyait Python/FastAPI ; le back est en **Laravel** (choix de
l'équipe). Les règles métier et de sécurité sont les mêmes :

| Cahier (Python) | Ici (Laravel) |
|---|---|
| Pydantic + `/api/docs` | FormRequest + JsonResource ; contrat dans `../frontend/docs/api/` |
| SQLAlchemy + Alembic | Eloquent + migrations, transactions et `FOR UPDATE SKIP LOCKED` |
| argon2-cffi | `HASH_DRIVER=argon2id` |
| PyJWT | `firebase/php-jwt` (accès 15 min) + cookie de rafraîchissement à rotation |
| cryptography (AES-GCM) | `openssl` AES-256-GCM + HMAC-SHA256 (index aveugle) |
| segno | `chillerlan/php-qrcode` |
| Worker arq / boucle | `php artisan outbox:send` (planifié toutes les 10 s) |
| Jinja2 (`/f/{slug}`) | Blade (lot « Fiches ») |
| `bytea` | texte base64 / hexadécimal (PDO gère mal les octets bruts) |

## Ce qui est fait (lot « Inscription »)

| Route | Rôle |
|---|---|
| `GET /event/status` | Heure serveur, état `waiting`/`open`/`closed`, places restantes |
| `POST /auth/register` | Compte `pending` + code à 6 chiffres en file (Turnstile, 5/h par IP) |
| `POST /auth/verify-email` | Code (10 min, 5 essais, 15 min de blocage) → place + billet + session, `409 SEATS_FULL` ou liste d'attente |
| `POST /auth/resend-code` | 60 s entre deux envois, 5 par heure, réponse neutre |
| `POST /auth/login` · `/refresh` · `/logout` | JWT + cookie `HttpOnly; Secure; SameSite=Strict; Path=/api/v1/auth`, détection de réutilisation |
| `GET /me` | Profil, email **masqué** uniquement |

Commandes : `outbox:send`, `registrations:purge` (comptes non vérifiés > 24 h),
`event:setup` (réglages + places, idempotent), `blackmonth:keys` (clés du `.env`).

## Jeux, profil et administration (version de validation)

| Route | Rôle |
|---|---|
| `GET /games` | Les 2 jeux (quiz Vrai/Faux, QCM) avec les records du joueur |
| `POST /games/{code}/sessions` | Nouvelle partie : 12 questions tirées au sort, sans les réponses |
| `POST /game-sessions/{id}/ready` | Question affichée : le chrono **serveur** démarre |
| `POST /game-sessions/{id}/answers` | Réponse (ou `null` = temps écoulé) → verdict, explication, points |
| `POST /game-sessions/{id}/finish` | Bilan : score, précision, série, durée, record, rang |
| `GET /me/stats` | Profil joueur : total, rang, temps de jeu, précision, par jeu, dernières parties |
| `GET /leaderboard` | Somme des meilleurs scores par jeu (`DISTINCT ON` + `ROW_NUMBER`), prénom + initiale |
| `GET /admin/dashboard` | Événement, inscriptions, stats des jeux, questions difficiles, 7 jours |
| `GET /admin/participants` | Recherche (nom, email exact via son empreinte, billet), filtre, pagination, emails masqués |
| `PATCH /admin/event` | Phase forcée (`manual_state`), inscriptions ouvertes/fermées, horaires |
| `POST /admin/event/demo` | Démo : ouverture dans N minutes pour tout le monde (journal d'audit) |

Les jeux renvoient `403 GAMES_NOT_OPEN` hors de l'ouverture ; `/admin/*` exige le
rôle `editor` ou `super_admin` (middleware `role:`). Le score est calculé côté
serveur : 100 points, jusqu'à +50 de rapidité (temps mesuré entre `ready` et la
réponse, 1,5 s de tolérance réseau), jusqu'à +50 de série.

**Bilingue** : l'API lit `Accept-Language` (`en` par défaut, `fr`) et renvoie
`Content-Language`. Les messages sont des clés anglaises (`__()`), traduites dans
`lang/fr.json` ; les contenus des jeux sont stockés dans les deux langues.

Commandes ajoutées :

| Commande | Effet |
|---|---|
| `event:demo {minutes=10} {--duration=120}` | Démo de présentation : ouverture dans N minutes (0 = tout de suite) |
| `staff:create {email} --role=super_admin --generate` | Compte staff ; mot de passe demandé, ou généré et affiché une fois |
| `demo:populate {--players=24}` | Joueurs fictifs (`@demo.invalid`) et parties, pour la démo ; refusé en production |

## Démarrer en local (Windows)

Prérequis : PHP 8.4+ avec `pdo_pgsql`, `gd`, `sodium` ; Composer ; Docker.

```powershell
# 1. Base PostgreSQL jetable (identifiants de développement uniquement)
docker run -d --name bm-pg-test -e POSTGRES_USER=blackmonth -e POSTGRES_PASSWORD=blackmonth_test -e POSTGRES_DB=blackmonth_test -p 127.0.0.1:55432:5432 postgres:18-alpine
docker exec bm-pg-test psql -U blackmonth -d blackmonth_test -c "CREATE DATABASE blackmonth_dev"

# 2. Dépendances et configuration
composer install
Copy-Item .env.example .env
# Dans .env : DB_PORT=55432, DB_DATABASE=blackmonth_dev,
#             DB_PASSWORD=blackmonth_test, BM_REFRESH_COOKIE_SECURE=false
php artisan key:generate
php artisan blackmonth:keys --write
php artisan migrate --seed

# 3. API + envoi des emails (deux terminaux)
php artisan serve
php artisan schedule:work
```

En local, les emails sont écrits dans `storage/logs/laravel.log`
(`MAIL_MAILER=log`) : le code à 6 chiffres s'y trouve.

Pour tester l'appli Flutter avec cette API, depuis `../frontend` :

```powershell
python tool/serve_web.py "$HOME\Downloads\web-build" --api http://127.0.0.1:8000
```

## Tests

Sur un vrai PostgreSQL (port 55432 en local, service Docker en CI) :

```powershell
php artisan test
vendor/bin/pint --test
```

Ils couvrent notamment : la course aux places (verrou `SKIP LOCKED` vu
depuis une seconde connexion), le `409` sans consommer le code, la liste
d'attente, les limites de requêtes, la rotation et la réutilisation des
jetons, l'absence de l'email en clair en base et dans les réponses, la
signature des billets et la file d'emails.
