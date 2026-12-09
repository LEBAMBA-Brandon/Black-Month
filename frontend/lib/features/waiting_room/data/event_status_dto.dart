import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/event_status.dart';

part 'event_status_dto.freezed.dart';
part 'event_status_dto.g.dart';

/// Réponse de `GET /api/v1/event/status` (section 8.2).
@freezed
abstract class EventStatusDto with _$EventStatusDto {
  const EventStatusDto._();

  const factory EventStatusDto({
    required DateTime serverTime,
    required String state,
    required DateTime opensAt,
    required DateTime closesAt,
    required int seatsRemaining,
    required bool registrationOpen,
  }) = _EventStatusDto;

  factory EventStatusDto.fromJson(Map<String, Object?> json) =>
      _$EventStatusDtoFromJson(json);

  EventStatus toEntity({
    required Duration clockOffset,
    required DateTime fetchedAt,
    bool isStale = false,
  }) => EventStatus(
    phase: EventPhase.fromApi(state),
    opensAt: opensAt.toUtc(),
    closesAt: closesAt.toUtc(),
    seatsRemaining: seatsRemaining,
    registrationOpen: registrationOpen,
    clockOffset: clockOffset,
    fetchedAt: fetchedAt,
    isStale: isStale,
  );
}
