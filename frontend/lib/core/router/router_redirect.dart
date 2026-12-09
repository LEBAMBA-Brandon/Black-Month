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
      final String home = role.isStaff
          ? RoutePaths.staff
          : (phase == EventPhase.open
                ? RoutePaths.games
                : RoutePaths.waitingRoom);

      // Après connexion (ou inscription) : retour à la page demandée, si elle
      // est autorisée.
      if (_isEntryPath(path) || path == RoutePaths.register) {
        final Uri? target = _safeFrom(from);
        if (target != null &&
            !_isEntryPath(target.path) &&
            target.path != RoutePaths.register &&
            resolveRedirect(location: target, session: session, phase: phase) ==
                null) {
          return target.toString();
        }
        return home;
      }

      if (path == RoutePaths.forbidden) return null;

      if (role.isStaff) {
        // Le staff ne joue pas et n'a pas de salle d'attente.
        if (path == RoutePaths.games || path == RoutePaths.waitingRoom) {
          return RoutePaths.staff;
        }
        return null;
      }

      // Participant.
      if (path.startsWith(RoutePaths.staff)) return RoutePaths.forbidden;
      if (path == RoutePaths.games && phase != EventPhase.open) {
        return RoutePaths.waitingRoom;
      }
      if (path == RoutePaths.waitingRoom && phase == EventPhase.open) {
        return RoutePaths.games;
      }
      return null;
  }
}

/// Pages « d'entrée » qui ne sont jamais une destination finale.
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
