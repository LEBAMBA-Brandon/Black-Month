import 'package:sembast/sembast.dart';

import '../storage/local_database.dart';
import 'pending_action.dart';

/// File persistante des actions de jeu en attente de réseau.
abstract interface class SyncQueue {
  Future<void> enqueue(PendingAction action);

  /// Les [limit] plus anciennes actions, dans l'ordre où elles ont été faites.
  Future<List<PendingAction>> peekBatch(int limit);

  Future<void> remove(List<String> idempotencyKeys);

  /// Nombre d'actions en attente, mis à jour en direct (bandeau F-41).
  Stream<int> watchCount();
}

/// Implémentation sembast : IndexedDB sur le web, la file survit à la
/// fermeture de l'onglet et au redémarrage du téléphone.
class SembastSyncQueue implements SyncQueue {
  SembastSyncQueue(this._db);

  final Database _db;
  final StoreRef<String, Map<String, Object?>> _store =
      LocalStores.pendingActions;

  @override
  Future<void> enqueue(PendingAction action) =>
      _store.record(action.idempotencyKey).put(_db, action.toJson());

  @override
  Future<List<PendingAction>> peekBatch(int limit) async {
    final List<RecordSnapshot<String, Map<String, Object?>>> records =
        await _store.find(
          _db,
          finder: Finder(
            sortOrders: <SortOrder<Object?>>[SortOrder('client_timestamp')],
            limit: limit,
          ),
        );
    final List<PendingAction> actions = <PendingAction>[];
    for (final RecordSnapshot<String, Map<String, Object?>> r in records) {
      try {
        actions.add(PendingAction.fromJson(r.value));
      } on Object {
        // Enregistrement corrompu : on le retire pour ne pas bloquer la file.
        await _store.record(r.key).delete(_db);
      }
    }
    return actions;
  }

  @override
  Future<void> remove(List<String> idempotencyKeys) async {
    if (idempotencyKeys.isEmpty) return;
    await _store.records(idempotencyKeys).delete(_db);
  }

  @override
  Stream<int> watchCount() => _store.query().onCount(_db);
}
