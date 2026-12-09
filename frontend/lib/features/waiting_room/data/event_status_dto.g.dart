// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_status_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventStatusDto _$EventStatusDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_EventStatusDto',
  json,
  ($checkedConvert) {
    final val = _EventStatusDto(
      serverTime: $checkedConvert(
        'server_time',
        (v) => DateTime.parse(v as String),
      ),
      state: $checkedConvert('state', (v) => v as String),
      opensAt: $checkedConvert('opens_at', (v) => DateTime.parse(v as String)),
      closesAt: $checkedConvert(
        'closes_at',
        (v) => DateTime.parse(v as String),
      ),
      seatsRemaining: $checkedConvert(
        'seats_remaining',
        (v) => (v as num).toInt(),
      ),
      registrationOpen: $checkedConvert('registration_open', (v) => v as bool),
    );
    return val;
  },
  fieldKeyMap: const {
    'serverTime': 'server_time',
    'opensAt': 'opens_at',
    'closesAt': 'closes_at',
    'seatsRemaining': 'seats_remaining',
    'registrationOpen': 'registration_open',
  },
);

Map<String, dynamic> _$EventStatusDtoToJson(_EventStatusDto instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime.toIso8601String(),
      'state': instance.state,
      'opens_at': instance.opensAt.toIso8601String(),
      'closes_at': instance.closesAt.toIso8601String(),
      'seats_remaining': instance.seatsRemaining,
      'registration_open': instance.registrationOpen,
    };
