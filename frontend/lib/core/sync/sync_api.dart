import 'package:dio/dio.dart';

import '../errors/app_failure.dart';
import '../network/api_call.dart';
import 'pending_action.dart';

/// Résultat du serveur pour UNE action du lot (section 9.2).
sealed class SyncOutcome {
  const SyncOutcome();

  /// Action comptée.
  static const SyncOutcome accepted = SyncAccepted();

  /// Déjà reçue (même `idempotency_key`) : ignorée sans erreur.
  static const SyncOutcome duplicate = SyncDuplicate();

  /// Refusée (hors fenêtre, déjà répondu...) : retirée de la file, avec un
  /// message clair pour le joueur.
  const factory SyncOutcome.rejected({
    required String code,
    required String message,
  }) = SyncRejected;
}

final class SyncAccepted extends SyncOutcome {
  const SyncAccepted();
}

final class SyncDuplicate extends SyncOutcome {
  const SyncDuplicate();
}

final class SyncRejected extends SyncOutcome {
  const SyncRejected({required this.code, required this.message});
  final String code;
  final String message;
}

/// Envoi d'un lot d'actions à `POST /sync`.
abstract interface class SyncApi {
  /// Renvoie le résultat par `idempotency_key`. Une clé absente de la réponse
  /// n'a pas été traitée : elle reste en file. Lève une `AppFailure` si le
  /// lot entier échoue (réseau, 5xx...).
  Future<Map<String, SyncOutcome>> sendBatch(List<PendingAction> actions);
}

/// Implémentation HTTP. Contrat proposé au back (à figer dans l'OpenAPI) :
///
/// ```json
/// // requête
/// { "actions": [ { "idempotency_key", "type", "payload", "client_timestamp" } ] }
/// // réponse
/// { "results": [ { "idempotency_key", "status": "accepted|duplicate|rejected",
///                  "error": { "code", "message" } } ] }
/// ```
class DioSyncApi implements SyncApi {
  DioSyncApi(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, SyncOutcome>> sendBatch(List<PendingAction> actions) {
    return guardApiCall(() async {
      final Response<Object?> response = await _dio.post<Object?>(
        '/sync',
        data: <String, Object?>{
          'actions': actions.map((PendingAction a) => a.toApiJson()).toList(),
        },
      );
      final Map<String, Object?> body = requireJsonObject(response.data);
      final List<Map<String, Object?>> results = requireJsonList(
        body['results'],
      );
      return <String, SyncOutcome>{
        for (final Map<String, Object?> r in results)
          if (r['idempotency_key'] case final String key) key: _parse(r),
      };
    });
  }

  SyncOutcome _parse(Map<String, Object?> result) {
    switch (result['status']) {
      case 'accepted':
        return SyncOutcome.accepted;
      case 'duplicate':
        return SyncOutcome.duplicate;
      case 'rejected':
        final Object? error = result['error'];
        if (error case {
          'code': final String code,
          'message': final String message,
        }) {
          return SyncOutcome.rejected(code: code, message: message);
        }
        return const SyncOutcome.rejected(
          code: 'REJECTED',
          message: 'Une action hors ligne n\'a pas pu être prise en compte.',
        );
      default:
        throw const UnknownFailure();
    }
  }
}
