import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/api_call.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/storage/local_database.dart';
import '../domain/event_repository.dart';
import '../domain/event_status.dart';
import 'event_status_dto.dart';

part 'event_repository_impl.g.dart';

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl({
    required this._dio,
    required this._cache,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final KeyValueCache _cache;
  final DateTime Function() _clock;

  static const String _cacheKey = 'event.status';

  @override
  Future<EventStatus> fetchStatus() async {
    try {
      final DateTime sentAt = _clock();
      final Response<Object?> response = await guardApiCall(
        () => _dio.get<Object?>('/event/status'),
      );
      final DateTime receivedAt = _clock();
      final EventStatusDto dto = await guardApiCall(
        () async => EventStatusDto.fromJson(requireJsonObject(response.data)),
      );
      final Duration offset = computeClockOffset(
        serverTime: dto.serverTime,
        requestSentAt: sentAt,
        responseReceivedAt: receivedAt,
      );
      await _cache.write(_cacheKey, <String, Object?>{
        'status': dto.toJson(),
        'clock_offset_ms': offset.inMilliseconds,
        'fetched_at': receivedAt.toUtc().toIso8601String(),
      });
      return dto.toEntity(clockOffset: offset, fetchedAt: receivedAt);
    } on AppFailure catch (failure) {
      if (!failure.isRetryable) rethrow;
      final EventStatus? cached = await _readCache();
      if (cached == null) rethrow;
      return cached;
    }
  }

  /// Dernier état connu : le compte à rebours continue hors ligne avec le
  /// dernier décalage mesuré (section 9.1).
  Future<EventStatus?> _readCache() async {
    final Map<String, Object?>? raw = await _cache.read(_cacheKey);
    if (raw == null) return null;
    try {
      final Object? status = raw['status'];
      final Object? offsetMs = raw['clock_offset_ms'];
      final Object? fetchedAt = raw['fetched_at'];
      if (status is! Map || offsetMs is! int || fetchedAt is! String) {
        return null;
      }
      return EventStatusDto.fromJson(Map<String, Object?>.from(status))
          .toEntity(
            clockOffset: Duration(milliseconds: offsetMs),
            fetchedAt: DateTime.parse(fetchedAt).toLocal(),
            isStale: true,
          );
    } on Object {
      return null;
    }
  }
}

@Riverpod(keepAlive: true)
EventRepository eventRepository(Ref ref) => EventRepositoryImpl(
  dio: ref.watch(dioProvider),
  cache: ref.watch(keyValueCacheProvider),
);
