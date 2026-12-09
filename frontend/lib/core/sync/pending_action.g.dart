// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_action.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PendingAction _$PendingActionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_PendingAction',
  json,
  ($checkedConvert) {
    final val = _PendingAction(
      idempotencyKey: $checkedConvert('idempotency_key', (v) => v as String),
      type: $checkedConvert(
        'type',
        (v) => $enumDecode(_$PendingActionTypeEnumMap, v),
      ),
      payload: $checkedConvert('payload', (v) => v as Map<String, dynamic>),
      clientTimestamp: $checkedConvert(
        'client_timestamp',
        (v) => DateTime.parse(v as String),
      ),
      attempts: $checkedConvert('attempts', (v) => (v as num?)?.toInt() ?? 0),
    );
    return val;
  },
  fieldKeyMap: const {
    'idempotencyKey': 'idempotency_key',
    'clientTimestamp': 'client_timestamp',
  },
);

Map<String, dynamic> _$PendingActionToJson(_PendingAction instance) =>
    <String, dynamic>{
      'idempotency_key': instance.idempotencyKey,
      'type': _$PendingActionTypeEnumMap[instance.type]!,
      'payload': instance.payload,
      'client_timestamp': instance.clientTimestamp.toIso8601String(),
      'attempts': instance.attempts,
    };

const _$PendingActionTypeEnumMap = {
  PendingActionType.collectFact: 'collect_fact',
  PendingActionType.answerQuestion: 'answer_question',
};
