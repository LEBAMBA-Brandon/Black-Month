import 'dart:async';
import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../errors/app_failure.dart';
import '../network/network_providers.dart';
import '../platform/platform_providers.dart';
import '../storage/local_database.dart';
import 'pending_action.dart';
import 'sync_api.dart';
import 'sync_queue.dart';
import 'sync_service.dart';

part 'sync_controller.g.dart';

@Riverpod(keepAlive: true)
SyncQueue syncQueue(Ref ref) =>
    SembastSyncQueue(ref.watch(localDatabaseProvider));

@Riverpod(keepAlive: true)
SyncApi syncApi(Ref ref) => DioSyncApi(ref.watch(dioProvider));

@Riverpod(keepAlive: true)
SyncService syncService(Ref ref) => SyncService(
  api: ref.watch(syncApiProvider),
  queue: ref.watch(syncQueueProvider),
);

/// État affiché par le bandeau de synchro (F-41).
class SyncState {
  const SyncState({
    this.pendingCount = 0,
    this.isSyncing = false,
    this.lastFailure,
    this.rejectedMessages = const <String>[],
    this.lastSyncedAt,
  });

  final int pendingCount;
  final bool isSyncing;
  final AppFailure? lastFailure;

  /// Messages des actions refusées par le serveur, à montrer au joueur.
  final List<String> rejectedMessages;
  final DateTime? lastSyncedAt;

  bool get isUpToDate => pendingCount == 0 && !isSyncing;

  SyncState copyWith({
    int? pendingCount,
    bool? isSyncing,
    AppFailure? lastFailure,
    bool clearFailure = false,
    List<String>? rejectedMessages,
    DateTime? lastSyncedAt,
  }) {
    return SyncState(
      pendingCount: pendingCount ?? this.pendingCount,
      isSyncing: isSyncing ?? this.isSyncing,
      lastFailure: clearFailure ? null : (lastFailure ?? this.lastFailure),
      rejectedMessages: rejectedMessages ?? this.rejectedMessages,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

/// Orchestration de la synchro : met en file, vide dès que le réseau revient,
/// réessaie avec une attente qui double (2 s, 4 s, 8 s... jusqu'à 60 s).
///
/// Note pédagogique : en GetX ce serait un `GetxService` permanent. Ici c'est
/// un `Notifier` `keepAlive` : il vit tout le temps de l'appli et l'UI ne
/// fait que lire son état avec `ref.watch(syncControllerProvider)`.
@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  static const Duration _minBackoff = Duration(seconds: 2);
  static const Duration _maxBackoff = Duration(seconds: 60);
  static const Uuid _uuid = Uuid();

  Timer? _retryTimer;
  Duration _backoff = _minBackoff;
  bool _flushing = false;

  @override
  SyncState build() {
    final StreamSubscription<int> countSub = ref
        .watch(syncQueueProvider)
        .watchCount()
        .listen((int count) {
          state = state.copyWith(pendingCount: count);
          if (count > 0) _scheduleFlush(Duration.zero);
        });

    // Le réseau revient : on vide la file tout de suite, sans attendre le
    // prochain essai programmé.
    ref.listen<bool>(networkStatusProvider, (bool? previous, bool online) {
      if (online && previous != true) {
        _backoff = _minBackoff;
        _scheduleFlush(Duration.zero);
      }
    });

    ref.onDispose(() {
      countSub.cancel();
      _retryTimer?.cancel();
    });
    return const SyncState();
  }

  /// Enregistre une action de jeu. Elle part tout de suite si le réseau est
  /// là, sinon dès son retour. Renvoie la clé d'idempotence générée.
  Future<String> enqueue({
    required PendingActionType type,
    required Map<String, Object?> payload,
  }) async {
    final PendingAction action = PendingAction(
      idempotencyKey: _uuid.v4(),
      type: type,
      payload: payload,
      clientTimestamp: DateTime.now().toUtc(),
    );
    await ref.read(syncQueueProvider).enqueue(action);
    _scheduleFlush(Duration.zero);
    return action.idempotencyKey;
  }

  /// Relance manuelle (bouton « Réessayer » du bandeau).
  void retryNow() {
    _backoff = _minBackoff;
    _scheduleFlush(Duration.zero);
  }

  /// Le joueur a lu les messages d'actions refusées.
  void dismissRejected() {
    state = state.copyWith(rejectedMessages: const <String>[]);
  }

  void _scheduleFlush(Duration delay) {
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => unawaited(_flushAll()));
  }

  Future<void> _flushAll() async {
    if (_flushing) return;
    _flushing = true;
    state = state.copyWith(isSyncing: true);
    try {
      final SyncService service = ref.read(syncServiceProvider);
      SyncFlushResult result;
      do {
        result = await service.flush();
        if (result.rejected.isNotEmpty) {
          state = state.copyWith(
            rejectedMessages: <String>[
              ...state.rejectedMessages,
              ...result.rejected.map((SyncRejected r) => r.message),
            ],
          );
        }
      } while (result.hasMore && result.failure == null);

      final AppFailure? failure = result.failure;
      if (failure == null) {
        _backoff = _minBackoff;
        state = state.copyWith(
          isSyncing: false,
          clearFailure: true,
          lastSyncedAt: DateTime.now(),
        );
      } else {
        state = state.copyWith(isSyncing: false, lastFailure: failure);
        // Session expirée : on attend la reconnexion, inutile d'insister.
        if (failure is! UnauthenticatedFailure) {
          _scheduleFlush(_backoff);
          _backoff = Duration(
            milliseconds: math.min(
              _backoff.inMilliseconds * 2,
              _maxBackoff.inMilliseconds,
            ),
          );
        }
      }
    } on Object {
      // Erreur locale imprévue (IndexedDB...) : on garde la file et on réessaie.
      state = state.copyWith(
        isSyncing: false,
        lastFailure: const UnknownFailure(),
      );
      _scheduleFlush(_maxBackoff);
    } finally {
      _flushing = false;
    }
  }
}
