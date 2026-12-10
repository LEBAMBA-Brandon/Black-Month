<p align="center">
  <img src="docs/brand/logo.svg" alt="Black Month Science" width="140">
</p>

<h1 align="center">Black Month Science</h1>

<p align="center">
  <strong>Plateforme d'événement · Event platform</strong><br>
  Inscription, compte à rebours en direct, intro animée et deux jeux de science, en anglais et en français, en clair comme en sombre.
</p>

---

## L'événement en une minute

1. **S'inscrire** : le participant crée son compte, vérifie son email avec un code à 6 chiffres, puis reçoit une place et un billet (300 places, puis une liste d'attente).
2. **Patienter** : compte à rebours plein écran, calé sur l'horloge du serveur, aux chiffres qui glissent. Les 10 dernières secondes pulsent sur un anneau.
3. **Déverrouiller** : à zéro, l'appli s'ouvre toute seule sur une **intro animée** (le logo se dessine orbite par orbite, puis le titre et les confettis).
4. **Jouer** à deux jeux sur les scientifiques noirs et la science africaine :
   - **Vrai ou Faux éclair** (quiz) : 10 affirmations tirées au sort parmi 12, 10 s chacune ;
   - **Défi Science** (QCM) : 10 questions à 4 choix tirées parmi 12, 20 s chacune, avec une explication après chaque réponse.
   - Au clavier : touches 1 à 4 pour répondre, Entrée pour continuer.

   Les scores sont calculés **par le serveur** : 100 points par bonne réponse, jusqu'à +50 de rapidité et jusqu'à +50 de série. On peut rejouer ; seul le meilleur score compte.
5. **Se comparer** : classement avec podium animé, et un profil avec meilleurs scores, temps de jeu, précision, meilleure série et dernières parties.
6. **Piloter** : tableau de bord admin avec pilotage de l'événement (dont la **démo « dans 10 min »**), indicateurs, inscriptions sur 7 jours, statistiques des jeux, questions les plus ratées, et liste des participants avec recherche.

**Bilingue** : anglais par défaut, français en un clic (bouton **EN / FR**, mémorisé sur l'appareil ; l'API répond dans la même langue).
**Thèmes** : clair, sombre, ou celui du système.

## Identité : le Royaume-Uni rencontre le Gabon

Le logo est un médaillon bleu marine. Trois orbites aux couleurs du Gabon (vert, or, bleu) tournent autour d'un **cœur rouge**, le rouge britannique cerclé de blanc comme sur l'Union Jack. Un atome, deux drapeaux.

| Rôle | Couleur | Hex | Origine |
|---|---|---|---|
| Primaire | Vert forêt | `#009E60` | Gabon |
| Secondaire | Or soleil | `#FCD116` | Gabon |
| Accent | Bleu océan | `#3A75C4` | Gabon |
| Tertiaire | Rouge Union | `#C8102E` | Royaume-Uni |
| Surfaces / thème sombre | Bleu marine royal | `#012169` | Royaume-Uni |
| Contraste | Blanc | `#FFFFFF` | Les deux |

Les couleurs sont définies dans `frontend/lib/core/theme/app_theme.dart` (`BrandColors`, lu avec `context.brand`). Aucun écran ne code de couleur en dur. Les icônes (`favicon.png`, icônes PWA, `logo.svg`) sont générées par `frontend/tool/make_icons.py`.

## Dépôt

```
backend/    API Laravel 13 (PHP 8.4+, PostgreSQL) : comptes, places, jeux, stats, admin
frontend/   PWA Flutter 3.50 Web + WebAssembly (Riverpod, go_router)
docs/brand/ logo
.github/    CI/CD : tests, build Wasm, déploiement sur le VPS par SSH
```

Détails : [`backend/README.md`](backend/README.md) · [`frontend/README.md`](frontend/README.md).

## Démo de présentation (en local)

Prérequis : PHP 8.4+, Composer, Docker, Flutter 3.50.

```powershell
# 1. Base de données (identifiants de développement uniquement)
docker run -d --name bm-pg-test -e POSTGRES_USER=blackmonth -e POSTGRES_PASSWORD=blackmonth_test -e POSTGRES_DB=blackmonth_test -p 127.0.0.1:55432:5432 postgres:18-alpine
docker exec bm-pg-test psql -U blackmonth -d blackmonth_test -c "CREATE DATABASE blackmonth_dev"

# 2. API
cd backend
composer install
Copy-Item .env.example .env        # puis DB_PORT=55432, DB_DATABASE=blackmonth_dev, DB_PASSWORD=blackmonth_test
php artisan key:generate
php artisan blackmonth:keys --write
php artisan migrate --seed         # réglages, places, les 2 jeux et leurs 24 questions
php artisan demo:populate          # 24 joueurs fictifs pour remplir le classement (refusé en production)
php artisan staff:create admin@example.org --role=super_admin --generate
php artisan serve
```

`staff:create --generate` affiche une seule fois un mot de passe aléatoire dans votre terminal. Rangez-le dans un gestionnaire de mots de passe.

```powershell
# 3. Appli (depuis frontend/, second terminal)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```

**Le déroulé**
1. Dans une fenêtre, connectez-vous en admin. Vous arrivez sur le tableau de bord : cliquez sur **Démarrer dans 10 min** (ou lancez `php artisan event:demo 10`).
2. Dans une autre fenêtre ou sur un téléphone, inscrivez un participant. En local, les emails sont écrits dans le journal : le code se trouve dans `backend/storage/logs/laravel.log`. Le participant voit alors le compte à rebours.
3. À zéro, tous les participants voient l'intro, puis les jeux, sans recharger la page.
4. Pour rejouer la démo, cliquez de nouveau sur **Démarrer dans 10 min** : l'intro se rejoue pour tout le monde.

Raccourcis :
- `php artisan event:demo 0` ouvre tout de suite ;
- `--duration=120` règle la durée d'ouverture, en minutes ;
- les boutons **Ouvrir maintenant**, **Fermer les jeux** et **Revenir au calendrier** forcent l'état à la main.

## Qualité

| | Commandes | État |
|---|---|---|
| API | `php artisan test` · `vendor/bin/pint --test` | 54 tests sur un vrai PostgreSQL |
| Appli | `dart analyze` · `dart test` | 68 tests (dépôts, partie de jeu, gardes du routeur, validations) |

Sur ce PC Windows, la stratégie de contrôle d'application bloque `flutter test` et `flutter build web` : la CI les exécute sous Linux.

## Déploiement

Chaque push sur `main` lance les deux workflows : tests, build Wasm, puis déploiement sur le VPS par SSH une fois ses secrets configurés. La préparation du serveur (une seule fois) est décrite dans [`frontend/README.md`](frontend/README.md#déploiement).

## Vie privée

- Les emails sont chiffrés en base et toujours affichés masqués.
- Le classement n'affiche que le prénom et l'initiale du nom.
- La langue et le thème restent sur l'appareil.
- Un seul cookie technique, aucun traceur.
- Les textes juridiques restent des brouillons tant que l'organisation ne les a pas validés (`frontend/lib/features/legal/`).
