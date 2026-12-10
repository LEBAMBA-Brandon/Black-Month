import '../../features/auth/domain/auth_user.dart';
import '../../features/waiting_room/domain/event_status.dart';
import 'route_paths.dart';

/// État de session tel que le router le voit.
sealed class SessionStatus {
  const SessionStatus();
}

/// Session en cours de rétablissement (démarrage) ou en erreur.
final class SessionUnknown extends SessionStatus {
  const SessionUnknown();
}

final class SessionSignedOut extends SessionStatus {
  const SessionSignedOut();
}

final class SessionSignedIn extends SessionStatus {
  const SessionSignedIn(this.role);
  final UserRole role;
}

/// Garde centrale du router : fonction PURE, donc testable sans widget.
///
/// Renvoie le chemin vers lequel rediriger, ou `null` pour rester.
///
/// Rappel : ces gardes servent l'ergonomie. La sécurité réelle est côté
/// serveur (403 `FORBIDDEN` / `GAMES_NOT_OPEN` sur chaque route).
String? resolveRedirect({
  required Uri location,
  required SessionStatus session,
  required EventPhase? phase,
  bool introSeen = true,
}) {
  final String path = location.path;
  final String? from = location.queryParameters[RoutePaths.fromParam];

  // Textes juridiques : lisibles par tous, connecté ou non (section 12.3).
  if (_isLegalPath(path)) return null;

  switch (session) {
    case SessionUnknown():
      if (path == RoutePaths.splash) return null;
      return _withFrom(RoutePaths.splash, _isEntryPath(path) ? null : location);

    case SessionSignedOut():
      if (_isPublicPath(path)) return null;
      if (_isEntryPath(path)) {
        // Lien direct vers /inscription : après le splash, on y retourne.
        final Uri? target = _safeFrom(from);
        if (target != null && _isPublicPath(target.path)) {
          return target.toString();
        }
        return _withFrom(RoutePaths.login, target);
      }
      return _withFrom(RoutePaths.login, location);

    case SessionSignedIn(:final UserRole role):
      // L'intro animée se joue une fois, juste après l'ouverture des jeux.
      final String playerHome = phase == EventPhase.open
          ? (introSeen ? RoutePaths.games : RoutePaths.intro)
          : RoutePaths.waitingRoom;
      final String home = role.isStaff ? _staffHome(role) : playerHome;

      // Après connexion (ou inscription) : retour à la page demandée, si elle
      // est autorisée.
      if (_isEntryPath(path) || path == RoutePaths.register) {
        final Uri? target = _safeFrom(from);
        if (target != null &&
            !_isEntryPath(target.path) &&
            target.path != RoutePaths.register &&
            resolveRedirect(
                  location: target,
                  session: session,
                  phase: phase,
                  introSeen: introSeen,
                ) ==
                null) {
          return target.toString();
        }
        return home;
      }

      if (path == RoutePaths.forbidden) return null;

      if (role.isStaff) {
        // Le staff ne joue pas : ni salle d'attente, ni intro, ni profil.
        if (_isPlayerOnlyPath(path)) return _staffHome(role);
        // Administration : éditeurs et super-admins uniquement.
        if (path.startsWith(RoutePaths.admin) && !_canAdmin(role)) {
          return RoutePaths.forbidden;
        }
        return null;
      }

      // Participant.
      if (path.startsWith(RoutePaths.staff) ||
          path.startsWith(RoutePaths.admin)) {
        return RoutePaths.forbidden;
      }
      final bool open = phase == EventPhase.open;
      if ((_isGamePath(path) || path == RoutePaths.intro) && !open) {
        return RoutePaths.waitingRoom;
      }
      if (path == RoutePaths.waitingRoom && open) return playerHome;
      if (_isGamePath(path) && !introSeen) return RoutePaths.intro;
      return null;
  }
}

/// Pages « d'entrée » qui ne sont jamais une destination finale.
String _staffHome(UserRole role) =>
    _canAdmin(role) ? RoutePaths.admin : RoutePaths.staff;

bool _canAdmin(UserRole role) =>
    role == UserRole.editor || role == UserRole.superAdmin;

bool _isGamePath(String path) =>
    path == RoutePaths.games || path.startsWith('${RoutePaths.games}/');

bool _isPlayerOnlyPath(String path) =>
    _isGamePath(path) ||
    path == RoutePaths.waitingRoom ||
    path == RoutePaths.intro ||
    path == RoutePaths.profile;

bool _isEntryPath(String path) =>
    path == RoutePaths.home ||
    path == RoutePaths.splash ||
    path == RoutePaths.login;

/// Pages accessibles sans compte.
bool _isPublicPath(String path) =>
    path == RoutePaths.login || path == RoutePaths.register;

bool _isLegalPath(String path) => path.startsWith('/legal/');

/// N'accepte qu'un chemin interne (`/...`), jamais une URL externe :
/// évite une redirection ouverte vers un site malveillant.
Uri? _safeFrom(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final Uri? uri = Uri.tryParse(raw);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  if (!uri.path.startsWith('/') || uri.path.startsWith('//')) return null;
  return uri;
}

String _withFrom(String path, Uri? from) {
  if (from == null) return path;
  return Uri(
    path: path,
    queryParameters: <String, String>{RoutePaths.fromParam: from.toString()},
  ).toString();
}
