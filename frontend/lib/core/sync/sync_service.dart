import '../config/app_config.dart';
import '../errors/app_failure.dart';
import 'pending_action.dart';
import 'sync_api.dart';
import 'sync_queue.dart';

/// Résultat d'un envoi de lot.
class SyncFlushResult {
  const SyncFlushResult({
    required this.sentCount,
    this.rejected = const <SyncRejected>[],
    this.failure,
    this.hasMore = false,
  });

  /// Actions traitées par le serveur (acceptées, en double ou refusées) et
  /// donc retirées de la file.
  final int sentCount;

  /// Actions refusées, à signaler au joueur avec leur message.
  final List<SyncRejected> rejected;

  /// Erreur qui a empêché l'envoi du lot : les actions restent en file.
  final AppFailure? failure;

  /// Vrai si le lot était plein : il reste peut-être d'autres actions.
  final bool hasMore;
}

/// Vide la file d'actions hors ligne, un lot à la fois.
///
/// Règle d'or : une action ne quitte la file QUE si le serveur a répondu pour
/// elle. Réseau coupé, 5xx, réponse illisible : tout reste en file.
class SyncService {
  SyncService({
    required this._api,
    required this._queue,
    this.batchSize = AppConfig.syncBatchSize,
  });

  final SyncApi _api;
  final SyncQueue _queue;
  final int batchSize;

  Future<SyncFlushResult> flush() async {
    final List<PendingAction> batch = await _queue.peekBatch(batchSize);
    if (batch.isEmpty) return const SyncFlushResult(sentCount: 0);

    final Map<String, SyncOutcome> outcomes;
    try {
      outcomes = await _api.sendBatch(batch);
    } on AppFailure catch (failure) {
      return SyncFlushResult(sentCount: 0, failure: failure);
    }

    final List<String> processed = <String>[];
    final List<SyncRejected> rejected = <SyncRejected>[];
    for (final PendingAction action in batch) {
      final SyncOutcome? outcome = outcomes[action.idempotencyKey];
      switch (outcome) {
        case null:
          // Pas de réponse pour cette action : elle reste en file.
          break;
        case SyncAccepted() || SyncDuplicate():
          processed.add(action.idempotencyKey);
        case SyncRejected():
          processed.add(action.idempotencyKey);
          rejected.add(outcome);
      }
    }

    if (processed.isNotEmpty) await _queue.remove(processed);
    return SyncFlushResult(
      sentCount: processed.length,
      rejected: rejected,
      hasMore: batch.length == batchSize && processed.isNotEmpty,
    );
  }
}
