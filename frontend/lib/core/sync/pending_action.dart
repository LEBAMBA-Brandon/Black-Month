import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_action.freezed.dart';
part 'pending_action.g.dart';

/// Types d'actions de jeu « compatibles hors ligne » (section 9.1).
@JsonEnum(valueField: 'apiValue')
enum PendingActionType {
  /// `POST /games/hunt/collect` : `{ "slug" }`.
  collectFact('collect_fact'),

  /// `POST /games/quiz/answers` : `{ "question_id", "choice_id" }`.
  answerQuestion('answer_question');

  const PendingActionType(this.apiValue);
  final String apiValue;
}

/// Action de jeu enregistrée dans IndexedDB en attendant le réseau.
///
/// `idempotencyKey` (UUID v4 généré sur le téléphone) permet au serveur de
/// compter l'action une seule fois, même si elle est envoyée trois fois.
@freezed
abstract class PendingAction with _$PendingAction {
  const PendingAction._();

  const factory PendingAction({
    required String idempotencyKey,
    required PendingActionType type,
    required Map<String, Object?> payload,

    /// Horodatage client, en UTC : le serveur l'accepte s'il tombe dans la
    /// fenêtre d'ouverture (tolérance de 10 min, section 5.4).
    required DateTime clientTimestamp,
    @Default(0) int attempts,
  }) = _PendingAction;

  factory PendingAction.fromJson(Map<String, Object?> json) =>
      _$PendingActionFromJson(json);

  /// Corps envoyé dans `POST /sync` (`{ "actions": [ ... ] }`).
  Map<String, Object?> toApiJson() => <String, Object?>{
    'idempotency_key': idempotencyKey,
    'type': type.apiValue,
    'payload': payload,
    'client_timestamp': clientTimestamp.toUtc().toIso8601String(),
  };
}
