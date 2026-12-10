import 'package:sembast/sembast.dart';

import 'app_preferences.dart';

/// Lecture et écriture des préférences dans la base locale (IndexedDB).
class PreferencesStore {
  PreferencesStore(this._db);

  final Database _db;

  static final StoreRef<String, Map<String, Object?>> _store =
      stringMapStoreFactory.store('preferences');
  static const String _key = 'app';

  Future<AppPreferences> load() async {
    try {
      final Map<String, Object?>? raw = await _store.record(_key).get(_db);
      return raw == null
          ? const AppPreferences()
          : AppPreferences.fromJson(raw);
    } on Object {
      // Base locale illisible : on démarre avec les valeurs par défaut.
      return const AppPreferences();
    }
  }

  Future<void> save(AppPreferences preferences) =>
      _store.record(_key).put(_db, preferences.toJson());
}

/// Utilisé par `main.dart` avant le premier affichage (pas de flash de
/// thème ou de langue au démarrage).
Future<AppPreferences> loadInitialPreferences(Database db) =>
    PreferencesStore(db).load();
