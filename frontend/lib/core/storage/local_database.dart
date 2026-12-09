import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sembast/sembast.dart';

import 'database_factory_stub.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';

part 'local_database.g.dart';

/// Nom de la base IndexedDB. Changer de nom = repartir d'une base vide.
const String _databaseName = 'black_month.db';

/// Version du schéma local. À incrémenter avec une migration dans `onVersionChanged`.
const int _databaseVersion = 1;

/// Magasins (« stores ») de la base locale, déclarés à un seul endroit.
abstract final class LocalStores {
  /// File des actions de jeu hors ligne, clé = `idempotency_key`.
  static final StoreRef<String, Map<String, Object?>> pendingActions =
      stringMapStoreFactory.store('pending_actions');

  /// Petites valeurs en cache (profil masqué, dernier état d'événement...).
  static final StoreRef<String, Map<String, Object?>> cache =
      stringMapStoreFactory.store('cache');
}

/// Ouvre la base locale. Appelé une fois dans `main()` avant `runApp`.
Future<Database> openLocalDatabase({DatabaseFactory? factory}) async {
  return (factory ?? platformDatabaseFactory).openDatabase(
    _databaseName,
    version: _databaseVersion,
  );
}

/// La base est ouverte dans `main()` puis injectée par `overrideWithValue`.
/// Les tests l'injectent avec `databaseFactoryMemory`.
@Riverpod(keepAlive: true)
Database localDatabase(Ref ref) {
  throw StateError(
    'localDatabaseProvider doit être surchargé dans ProviderScope '
    '(voir main.dart).',
  );
}

/// Cache clé/valeur générique, utilisé par les DataSources locales.
class KeyValueCache {
  KeyValueCache(this._db);

  final Database _db;

  Future<Map<String, Object?>?> read(String key) =>
      LocalStores.cache.record(key).get(_db);

  Future<void> write(String key, Map<String, Object?> value) =>
      LocalStores.cache.record(key).put(_db, value);

  Future<void> delete(String key) => LocalStores.cache.record(key).delete(_db);
}

@Riverpod(keepAlive: true)
KeyValueCache keyValueCache(Ref ref) =>
    KeyValueCache(ref.watch(localDatabaseProvider));
