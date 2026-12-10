/// Configuration de l'application, injectée à la compilation.
///
/// En production, le front et l'API partagent le même domaine
/// (ex. `https://77-216-241-18.sslip.io` et `/api/v1`) : aucune valeur n'est
/// nécessaire. En développement, on peut viser une autre API avec :
///
/// ```
/// flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000/api/v1
/// ```
abstract final class AppConfig {
  static const String _apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Nom de l'environnement affiché dans les journaux (`dev`, `staging`, `prod`).
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  /// URL de base de l'API. Par défaut : même origine que la page + `/api/v1`.
  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
    final Uri base = Uri.base;
    if (base.scheme == 'http' || base.scheme == 'https') {
      return '${base.origin}/api/v1';
    }
    // Hors navigateur (tests VM) : valeur neutre, jamais appelée en réel.
    return 'http://localhost/api/v1';
  }

  /// Clé publique Cloudflare Turnstile (F-08). Par défaut : clé de TEST
  /// officielle de Cloudflare, qui valide toujours (le back doit alors
  /// utiliser la clé secrète de test). En recette/production, la CI passe la
  /// vraie clé : `--dart-define=TURNSTILE_SITE_KEY=...`.
  static const String turnstileSiteKey = String.fromEnvironment(
    'TURNSTILE_SITE_KEY',
    defaultValue: '1x00000000000000000000AA',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// Rafraîchissement de l'état de l'événement (F-18 : visible en < 30 s).
  static const Duration eventStatusPollInterval = Duration(seconds: 20);

  /// Taille d'un lot envoyé à `POST /sync` (section 9.2).
  static const int syncBatchSize = 50;
}
