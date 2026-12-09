import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'browser_bridge_stub.dart'
    if (dart.library.js_interop) 'browser_bridge_web.dart'
    as bridge;

part 'platform_providers.g.dart';

/// État de la connexion selon le navigateur. `navigator.onLine` peut se
/// tromper (Wi-Fi sans Internet) : la vraie preuve reste une requête réussie,
/// c'est pourquoi la file de synchro réessaie aussi d'elle-même.
@Riverpod(keepAlive: true)
class NetworkStatus extends _$NetworkStatus {
  StreamSubscription<bool>? _subscription;

  @override
  bool build() {
    _subscription = bridge.browserOnlineChanges.listen((bool online) {
      state = online;
    });
    ref.onDispose(() => _subscription?.cancel());
    return bridge.isBrowserOnline;
  }
}

/// Vrai quand une nouvelle version de l'appli est prête (bouton « Mettre à jour »).
@Riverpod(keepAlive: true)
class AppUpdate extends _$AppUpdate {
  StreamSubscription<void>? _subscription;

  @override
  bool build() {
    _subscription = bridge.appUpdateReadyEvents.listen((_) => state = true);
    ref.onDispose(() => _subscription?.cancel());
    return bridge.isAppUpdateReady;
  }

  void apply() => bridge.applyAppUpdate();
}
