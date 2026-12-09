import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/core/sync/pending_action.dart';
import 'package:black_month/core/sync/sync_api.dart';
import 'package:black_month/core/sync/sync_queue.dart';
import 'package:black_month/core/sync/sync_service.dart';
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';

class MockSyncApi extends Mock implements SyncApi {}

class MockSyncQueue extends Mock implements SyncQueue {}

void main() {
  late MockSyncApi api;
  late MockSyncQueue queue;
  late SyncService service;

  final PendingAction action = PendingAction(
    idempotencyKey: '4f9c2b1e-0d7a-4c35-9e61-2b8f0a1c3d55',
    type: PendingActionType.collectFact,
    payload: const <String, Object?>{'slug': 'k7f2'},
    clientTimestamp: DateTime.utc(2027, 2, 20, 10, 15),
  );
  final PendingAction other = PendingAction(
    idempotencyKey: '9a1d7c3e-5b2f-4e8a-8c0d-1f6e2b7a9c44',
    type: PendingActionType.answerQuestion,
    payload: const <String, Object?>{'question_id': 'q1', 'choice_id': 'b'},
    clientTimestamp: DateTime.utc(2027, 2, 20, 10, 16),
  );

  setUpAll(() => registerFallbackValue(<PendingAction>[]));

  setUp(() {
    api = MockSyncApi();
    queue = MockSyncQueue();
    service = SyncService(api: api, queue: queue);
    when(() => queue.remove(any())).thenAnswer((_) async {});
  });

  test('garde les actions en file quand le réseau est coupé', () async {
    when(() => queue.peekBatch(50)).thenAnswer((_) async => [action]);
    when(() => api.sendBatch(any())).thenThrow(const AppFailure.network());

    final SyncFlushResult result = await service.flush();

    expect(result.sentCount, 0);
    expect(result.failure, isA<NetworkFailure>());
    verifyNever(() => queue.remove(any()));
  });

  test('retire les actions acceptées ou en double', () async {
    when(() => queue.peekBatch(50)).thenAnswer((_) async => [action]);
    when(
      () => api.sendBatch(any()),
    ).thenAnswer((_) async => {action.idempotencyKey: SyncOutcome.duplicate});

    final SyncFlushResult result = await service.flush();

    expect(result.sentCount, 1);
    verify(() => queue.remove([action.idempotencyKey])).called(1);
  });

  test('retire une action refusée et remonte son message', () async {
    when(() => queue.peekBatch(50)).thenAnswer((_) async => [action, other]);
    when(() => api.sendBatch(any())).thenAnswer(
      (_) async => {
        action.idempotencyKey: SyncOutcome.accepted,
        other.idempotencyKey: const SyncOutcome.rejected(
          code: 'OUT_OF_WINDOW',
          message: 'Réponse envoyée après la clôture des jeux.',
        ),
      },
    );

    final SyncFlushResult result = await service.flush();

    expect(result.sentCount, 2);
    expect(result.rejected.single.code, 'OUT_OF_WINDOW');
    verify(() => queue.remove([action.idempotencyKey, other.idempotencyKey]))
        .called(1);
  });

  test('garde une action sans réponse du serveur', () async {
    when(() => queue.peekBatch(50)).thenAnswer((_) async => [action, other]);
    when(() => api.sendBatch(any()))
        .thenAnswer((_) async => {action.idempotencyKey: SyncOutcome.accepted});

    final SyncFlushResult result = await service.flush();

    expect(result.sentCount, 1);
    verify(() => queue.remove([action.idempotencyKey])).called(1);
  });

  test('ne contacte pas le serveur si la file est vide', () async {
    when(() => queue.peekBatch(50)).thenAnswer((_) async => []);

    final SyncFlushResult result = await service.flush();

    expect(result.sentCount, 0);
    verifyNever(() => api.sendBatch(any()));
  });
}
