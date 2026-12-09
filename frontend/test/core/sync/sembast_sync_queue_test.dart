import 'package:black_month/core/storage/local_database.dart';
import 'package:black_month/core/sync/pending_action.dart';
import 'package:black_month/core/sync/sync_queue.dart';
import 'package:test/test.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  late Database db;
  late SembastSyncQueue queue;

  PendingAction actionAt(String key, int minute) => PendingAction(
    idempotencyKey: key,
    type: PendingActionType.collectFact,
    payload: <String, Object?>{'slug': key},
    clientTimestamp: DateTime.utc(2027, 2, 20, 10, minute),
  );

  setUp(() async {
    db = await openLocalDatabase(factory: newDatabaseFactoryMemory());
    queue = SembastSyncQueue(db);
  });

  tearDown(() => db.close());

  test('rend les actions dans l\'ordre où elles ont été faites', () async {
    await queue.enqueue(actionAt('b', 20));
    await queue.enqueue(actionAt('a', 5));
    await queue.enqueue(actionAt('c', 30));

    final List<PendingAction> batch = await queue.peekBatch(2);

    expect(batch.map((PendingAction a) => a.idempotencyKey), <String>[
      'a',
      'b',
    ]);
  });

  test('la même clé enregistrée deux fois ne crée qu\'une action', () async {
    await queue.enqueue(actionAt('a', 5));
    await queue.enqueue(actionAt('a', 5));

    expect(await queue.watchCount().first, 1);
  });

  test('remove retire seulement les clés données', () async {
    await queue.enqueue(actionAt('a', 5));
    await queue.enqueue(actionAt('b', 6));

    await queue.remove(<String>['a']);

    final List<PendingAction> left = await queue.peekBatch(10);
    expect(left.single.idempotencyKey, 'b');
  });
}
