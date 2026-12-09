import 'package:dio/dio.dart';

import 'app_failure.dart';

/// Traduit une erreur Dio en [AppFailure], en lisant le corps
/// `{ "error": { "code", "message", "fields" } }` renvoyé par FastAPI.
AppFailure mapDioException(DioException exception) {
  final Object? alreadyMapped = exception.error;
  if (alreadyMapped is AppFailure) return alreadyMapped;

  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      // Sur le web, une coupure réseau remonte souvent en `unknown` sans
      // réponse : on la traite comme un problème de réseau.
      return exception.response == null
          ? const NetworkFailure()
          : _fromResponse(exception.response!);
    case DioExceptionType.badResponse:
      final Response<Object?>? response = exception.response;
      return response == null
          ? const UnknownFailure()
          : _fromResponse(response);
  }
}

AppFailure _fromResponse(Response<Object?> response) {
  final int status = response.statusCode ?? 0;
  final _ApiError error = _ApiError.parse(response.data);

  switch (status) {
    case 400:
      return BadRequestFailure(error.message);
    case 401:
      return const UnauthenticatedFailure();
    case 403:
      return error.code == 'GAMES_NOT_OPEN'
          ? GamesNotOpenFailure(error.message)
          : ForbiddenFailure(error.message);
    case 404:
      return NotFoundFailure(error.message);
    case 409:
      return ConflictFailure(
        code: error.code ?? 'CONFLICT',
        message: error.message ?? 'Cette action a déjà été prise en compte.',
      );
    case 410:
      return OtpExpiredFailure(error.message);
    case 422:
      return ValidationFailure(
        message: error.message ?? 'Certains champs sont à corriger.',
        fields: error.fields,
      );
    case 429:
      return RateLimitedFailure(retryAfter: _retryAfter(response.headers));
    case 503:
      return ServerFailure(isMaintenance: error.code == 'MAINTENANCE');
  }
  if (status >= 500) return const ServerFailure();
  return const UnknownFailure();
}

Duration? _retryAfter(Headers headers) {
  final String? raw = headers.value('retry-after');
  if (raw == null) return null;
  final int? seconds = int.tryParse(raw.trim());
  return seconds == null ? null : Duration(seconds: seconds);
}

/// Lecture tolérante du corps d'erreur : jamais de `dynamic`, uniquement du
/// filtrage par motifs (Dart 3) sur des `Object?`.
final class _ApiError {
  const _ApiError({this.code, this.message, this.fields = const {}});

  final String? code;
  final String? message;
  final Map<String, String> fields;

  static _ApiError parse(Object? body) {
    if (body case {'error': final Map<Object?, Object?> error}) {
      return _ApiError(
        code: error['code'] is String ? error['code']! as String : null,
        message: error['message'] is String
            ? error['message']! as String
            : null,
        fields: _parseFields(error['fields']),
      );
    }
    return const _ApiError();
  }

  /// `fields` peut contenir `"email": "..."` ou `"email": ["...", "..."]`.
  static Map<String, String> _parseFields(Object? raw) {
    if (raw is! Map<Object?, Object?>) return const {};
    final Map<String, String> result = <String, String>{};
    raw.forEach((Object? key, Object? value) {
      if (key is! String) return;
      if (value is String) {
        result[key] = value;
      } else if (value is List<Object?>) {
        final String joined = value.whereType<String>().join('\n');
        if (joined.isNotEmpty) result[key] = joined;
      }
    });
    return result;
  }
}
