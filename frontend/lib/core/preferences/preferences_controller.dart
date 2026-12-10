import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../l10n/app_language.dart';
import '../platform/browser_bridge_stub.dart'
    if (dart.library.js_interop) '../platform/browser_bridge_web.dart'
    as bridge;
import '../storage/local_database.dart';
import 'app_preferences.dart';
import 'preferences_store.dart';

part 'preferences_controller.g.dart';

/// Préférences lues au démarrage, injectées par `main.dart`.
@Riverpod(keepAlive: true)
AppPreferences initialPreferences(Ref ref) => const AppPreferences();

@Riverpod(keepAlive: true)
PreferencesStore preferencesStore(Ref ref) =>
    PreferencesStore(ref.watch(localDatabaseProvider));

/// Langue, thème et intro vue.
///
/// Note pédagogique : un `Notifier` synchrone, comme un `GetxController`
/// avec des `.obs` ; mais l'état est UN objet immuable remplacé en entier
/// (`state = state.copyWith(...)`), ce qui rend chaque changement traçable.
@Riverpod(keepAlive: true)
class PreferencesController extends _$PreferencesController {
  @override
  AppPreferences build() {
    final AppPreferences initial = ref.watch(initialPreferencesProvider);
    bridge.rememberLanguage(initial.language.name);
    return initial;
  }

  void setLanguage(AppLanguage language) {
    bridge.rememberLanguage(language.name);
    _update(state.copyWith(language: language));
  }

  void toggleLanguage() => setLanguage(state.language.other);

  void setThemeMode(AppThemeMode mode) =>
      _update(state.copyWith(themeMode: mode));

  /// Clair ⇄ sombre (depuis « système », on part de la luminosité actuelle).
  void toggleTheme({required bool currentlyDark}) =>
      setThemeMode(currentlyDark ? AppThemeMode.light : AppThemeMode.dark);

  void markIntroSeen(String openingId) =>
      _update(state.copyWith(introSeenFor: openingId));

  void _update(AppPreferences next) {
    if (next == state) return;
    state = next;
    // Écriture en tâche de fond : un échec de stockage ne bloque pas l'écran.
    unawaited(
      ref.read(preferencesStoreProvider).save(next).catchError((Object _) {}),
    );
  }
}
