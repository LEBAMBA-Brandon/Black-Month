/// Chemins de l'appli. URLs propres (sans `#`) grâce à `usePathUrlStrategy`.
///
/// `/f/{slug}` n'est PAS ici : les pages publiques des fiches sont rendues en
/// HTML léger par le backend (F-21), sans charger Flutter.
abstract final class RoutePaths {
  static const String home = '/';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/inscription';
  static const String privacy = '/legal/confidentialite';
  static const String terms = '/legal/conditions';
  static const String waitingRoom = '/attente';
  static const String games = '/jeux';
  static const String staff = '/staff';
  static const String forbidden = '/acces-refuse';

  /// Paramètre qui mémorise la page demandée avant la connexion.
  static const String fromParam = 'from';
}
