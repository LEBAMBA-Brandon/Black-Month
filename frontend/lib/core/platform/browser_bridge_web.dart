import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

// Pont vers le navigateur, uniquement avec `dart:js_interop` et `package:web`
// (compatibles WebAssembly). `dart:html` et `package:js` ne compilent pas en
// Wasm : ne jamais les utiliser.

/// Vrai si le navigateur pense être en ligne.
bool get isBrowserOnline => web.window.navigator.onLine;

/// Émet `true` / `false` quand la connexion revient ou se coupe.
Stream<bool> get browserOnlineChanges {
  late final StreamController<bool> controller;
  StreamSubscription<web.Event>? online;
  StreamSubscription<web.Event>? offline;
  controller = StreamController<bool>.broadcast(
    onListen: () {
      online = web.EventStreamProviders.onlineEvent
          .forTarget(web.window)
          .listen((_) => controller.add(true));
      offline = web.EventStreamProviders.offlineEvent
          .forTarget(web.window)
          .listen((_) => controller.add(false));
    },
    onCancel: () async {
      await online?.cancel();
      await offline?.cancel();
    },
  );
  return controller.stream;
}

// Fonctions exposées par web/pwa.js.
@JS('bmUpdateReady')
external JSBoolean? get _bmUpdateReady;

@JS('bmApplyUpdate')
external JSFunction? get _bmApplyUpdateFn;

@JS('bmApplyUpdate')
external void _bmApplyUpdate();

/// Vrai si une nouvelle version de l'appli attend d'être activée.
bool get isAppUpdateReady => _bmUpdateReady?.toDart ?? false;

/// Émet quand le service worker signale une nouvelle version.
Stream<void> get appUpdateReadyEvents =>
    const web.EventStreamProvider<web.Event>('bm-update-ready')
        .forTarget(web.window)
        .map((_) {});

/// Active la nouvelle version puis recharge la page (déclenché par
/// l'utilisateur : jamais de rechargement forcé en pleine partie, section 9.3).
void applyAppUpdate() {
  if (_bmApplyUpdateFn != null) {
    _bmApplyUpdate();
  } else {
    web.window.location.reload();
  }
}

/// Recopie la langue pour l'écran de chargement HTML (web/flutter_bootstrap.js)
/// et pour l'attribut `lang` de la page (lecteurs d'écran).
void rememberLanguage(String code) {
  try {
    web.window.localStorage.setItem('bm_lang', code);
  } on Object {
    // Stockage bloqué (navigation privée stricte) : sans conséquence.
  }
  web.document.documentElement?.setAttribute('lang', code);
}
