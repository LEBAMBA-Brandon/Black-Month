# Black Month Science : front Flutter Web (WebAssembly)

PWA du cahier des charges, section 6.1 : Flutter 3.50 / Dart 3.14, Riverpod
(`@riverpod`), go_router, Dio, freezed, sembast (IndexedDB). Build
`--wasm` avec repli JavaScript automatique.

## Structure

```
lib/
  core/        config, thème (palette Gabon × Royaume-Uni, BrandColors),
               logo (CustomPainter), l10n (anglais / français), préférences
               (langue, thème, intro vue), animations (motion/), erreurs
               (sealed AppFailure), réseau (Dio, jeton, refresh, langue),
               stockage local, synchro hors ligne, router à gardes, pont
               navigateur (package:web, compatible Wasm)
  features/
    auth/          inscription, connexion, session (data/ domain/ presentation/)
    waiting_room/  compte à rebours animé calé sur l'heure du serveur
    intro/         animation d'ouverture, jouée une fois par ouverture
    games/         accueil, Quiz et QCM (chrono, verdict, bilan), classement
    profile/       profil joueur : scores, temps de jeu, précision, préférences
    admin/         tableau de bord, démo « dans 10 min », participants
    staff/         accueil du staff, filtré par rôle
    legal/         confidentialité et conditions, en anglais et en français
web/           index.html, flutter_bootstrap.js (wasmAllowList), sw.js, pwa.js
deploy/nginx/  en-têtes COOP/COEP/CSP, cache, proxy /api
tool/          stamp_service_worker.dart (version du service worker),
               make_icons.py (logo SVG, favicon, icônes PWA), serve_web.py
```

## Commandes

Sur ce PC Windows, la stratégie de contrôle d'application bloque
`gen_snapshot.exe` et `impellerc.exe`. Ce qui marche en local :

```powershell
flutter pub get
dart run build_runner build --force-jit --delete-conflicting-outputs
flutter analyze
dart test
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```

`flutter test` et `flutter build web` échouent en local sur `impellerc.exe`
(shaders de `material_ui`). La CI GitHub Actions les exécute sous Linux.

### Tester le build de la CI sur ce PC

Téléchargez l'artefact `web-build` (onglet Actions > une exécution >
Artifacts), dézippez-le, puis :

```powershell
python tool/serve_web.py "$HOME\Downloads\web-build"
```

N'utilisez pas `python -m http.server` : sous Windows il envoie `.mjs` en
`text/plain` et l'appli reste bloquée au chargement. `serve_web.py` envoie
les bons types MIME et les en-têtes COOP/COEP, et répond 503 sur `/api`
tant qu'il n'y a pas de back.

Build de production (fait par la CI) :

```powershell
flutter build web --release --wasm --web-content-hash --no-web-resources-cdn
dart run tool/stamp_service_worker.dart build/web
```

## Contrat d'API

Les DTOs (`*_dto.dart`, `auth_dtos.dart`) suivent `/api/docs` (FastAPI). Le
format de `POST /sync` est proposé dans `lib/core/sync/sync_api.dart` et
doit être figé dans l'OpenAPI avec le back.

L'inscription (`/inscription` : formulaire, code à 6 chiffres, liste
d'attente) s'appuie sur le contrat proposé dans
[`docs/api/inscription.md`](docs/api/inscription.md), à valider avec le back.

### Cloudflare Turnstile

Sans réglage, l'appli utilise la clé de **test** officielle de Cloudflare
(`1x00000000000000000000AA`), qui valide toujours : le back doit alors utiliser
la clé secrète de test `1x0000000000000000000000000000000AA`. Pour la recette
et la production, créez un widget Turnstile sur Cloudflare et ajoutez sa clé
publique dans GitHub : *Settings > Secrets and variables > Actions > Variables*,
nom `TURNSTILE_SITE_KEY`.

## Déploiement

`.github/workflows/frontend-web.yml` à la racine du dépôt :
PR = analyse, tests, build Wasm ; push sur `main` = recette (`staging`) ;
lancement manuel = production (environnement protégé).

### Préparer le VPS (une seule fois)

Depuis PowerShell, dans `E:\black_month\frontend` :

1. Créer la clé SSH réservée à GitHub Actions (appuyer deux fois sur Entrée
   quand une phrase de passe est demandée) :

   ```powershell
   ssh-keygen -t ed25519 -C "github-actions-blackmonth" -f "$HOME\.ssh\blackmonth_deploy"
   ```

2. Envoyer le dossier `deploy/` et la clé **publique** (`.pub`) sur le VPS :

   ```powershell
   scp -r deploy "$HOME\.ssh\blackmonth_deploy.pub" root@<IP_DU_VPS>:/root/
   ```

3. Lancer le script d'installation (le mot de passe root est demandé) :

   ```powershell
   ssh root@<IP_DU_VPS> "sed -i 's/\r$//' /root/deploy/vps/setup_vps.sh && bash /root/deploy/vps/setup_vps.sh --ssh-key-file /root/blackmonth_deploy.pub"
   ```

   Sans `--domain`, le site est servi sur `https://<ip-avec-tirets>.sslip.io`,
   un nom gratuit qui pointe déjà vers le VPS. Avec un vrai domaine, créer
   d'abord l'enregistrement DNS A vers l'IP, puis ajouter `--domain`.

4. Dans GitHub : *Settings > Environments > New environment* `staging`, puis
   y recopier les **secrets** et **variables** affichés à la fin du script.
   Pour `VPS_SSH_KEY`, copier la clé **privée** :

   ```powershell
   Get-Content "$HOME\.ssh\blackmonth_deploy" -Raw | Set-Clipboard
   ```

5. Relancer le workflow (*Actions > dernière exécution > Re-run all jobs*) :
   le job `deploy` envoie le build et vérifie les en-têtes en ligne.

L'API est attendue sur `http://127.0.0.1:8000` du VPS (option
`--api-upstream`) : le back n'a qu'à publier son conteneur sur ce port.
Tant qu'elle ne tourne pas, `/api/*` répond un JSON 503 que l'appli affiche
proprement.
