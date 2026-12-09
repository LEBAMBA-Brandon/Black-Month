import 'dart:async';

/// Garde le jeton d'accès JWT (15 min) **en mémoire uniquement**.
///
/// Sécurité (section 10.2) : jamais dans `localStorage` ni IndexedDB, lisibles
/// par n'importe quel script de la page. Le jeton de rafraîchissement, lui,
/// vit dans un cookie `HttpOnly` que Dart ne voit jamais : le navigateur
/// l'envoie tout seul sur `/api/v1/auth/*`.
class AccessTokenStore {
  String? _token;

  String? get token => _token;
  bool get hasToken => _token != null;

  void save(String token) => _token = token;
  void clear() => _token = null;
}

/// Événements de session émis par la couche réseau, écoutés par
/// l'`AuthController`. Ça évite une dépendance circulaire
/// (le client HTTP n'a pas à connaître le controller d'authentification).
enum SessionEvent { expired }

class SessionEvents {
  final StreamController<SessionEvent> _controller =
      StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;

  void emit(SessionEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  Future<void> dispose() => _controller.close();
}
