import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/core/errors/failure_mapper.dart';
import 'package:dio/dio.dart';
import 'package:test/test.dart';

DioException _badResponse(
  int status, {
  Object? body,
  Map<String, List<String>> headers = const <String, List<String>>{},
}) {
  final RequestOptions request = RequestOptions(path: '/test');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: body,
      headers: Headers.fromMap(headers),
    ),
  );
}

Map<String, Object?> _error(
  String code,
  String message, [
  Map<String, Object?> fields = const <String, Object?>{},
]) => <String, Object?>{
  'error': <String, Object?>{
    'code': code,
    'message': message,
    'fields': fields,
  },
};

void main() {
  test('409 SEATS_FULL garde le code et le message de l\'API', () {
    final AppFailure failure = mapDioException(
      _badResponse(
        409,
        body: _error('SEATS_FULL', 'Les 300 places sont prises.'),
      ),
    );

    expect(failure, isA<ConflictFailure>());
    expect((failure as ConflictFailure).isSeatsFull, isTrue);
    expect(failure.message, 'Les 300 places sont prises.');
  });

  test('403 GAMES_NOT_OPEN est distingué d\'un simple FORBIDDEN', () {
    expect(
      mapDioException(
        _badResponse(403, body: _error('GAMES_NOT_OPEN', 'Pas encore.')),
      ),
      isA<GamesNotOpenFailure>(),
    );
    expect(
      mapDioException(_badResponse(403, body: _error('FORBIDDEN', 'Non.'))),
      isA<ForbiddenFailure>(),
    );
  });

  test('422 lit les erreurs par champ, en texte ou en liste', () {
    final AppFailure failure = mapDioException(
      _badResponse(
        422,
        body: _error('VALIDATION_ERROR', 'Champs invalides', <String, Object?>{
          'email': 'Adresse invalide',
          'password': <String>['Trop court', 'Trop courant'],
        }),
      ),
    );

    final ValidationFailure validation = failure as ValidationFailure;
    expect(validation.fieldError('email'), 'Adresse invalide');
    expect(validation.fieldError('password'), 'Trop court\nTrop courant');
  });

  test('429 lit l\'en-tête Retry-After', () {
    final AppFailure failure = mapDioException(
      _badResponse(
        429,
        headers: <String, List<String>>{
          'retry-after': <String>['42'],
        },
      ),
    );

    expect(
      (failure as RateLimitedFailure).retryAfter,
      const Duration(seconds: 42),
    );
    expect(failure.message, contains('42 secondes'));
  });

  test('pas de réponse = NetworkFailure, réessayable', () {
    final AppFailure failure = mapDioException(
      DioException.connectionError(
        requestOptions: RequestOptions(path: '/test'),
        reason: 'offline',
      ),
    );

    expect(failure, isA<NetworkFailure>());
    expect(failure.isRetryable, isTrue);
  });

  test('un corps illisible donne quand même une erreur propre', () {
    expect(
      mapDioException(_badResponse(500, body: '<html>Bad gateway</html>')),
      isA<ServerFailure>(),
    );
    expect(mapDioException(_badResponse(418)), isA<UnknownFailure>());
  });
}
