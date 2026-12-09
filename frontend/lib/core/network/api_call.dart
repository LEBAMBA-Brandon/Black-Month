import 'package:dio/dio.dart';

import '../errors/app_failure.dart';
import '../errors/failure_mapper.dart';

/// Exécute un appel d'API et garantit qu'il ne lève QUE des [AppFailure].
///
/// Une réponse au format inattendu (champ manquant dans `fromJson`) devient
/// une [UnknownFailure] au lieu de faire planter l'appli.
Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on AppFailure {
    rethrow;
  } on DioException catch (e) {
    throw mapDioException(e);
  } on FormatException {
    throw const UnknownFailure();
  } on TypeError {
    throw const UnknownFailure();
  }
}

/// Lit un corps JSON objet, sinon lève [UnknownFailure].
Map<String, Object?> requireJsonObject(Object? body) {
  if (body is Map<String, Object?>) return body;
  if (body is Map) return Map<String, Object?>.from(body);
  throw const UnknownFailure();
}

/// Lit un corps JSON tableau d'objets, sinon lève [UnknownFailure].
List<Map<String, Object?>> requireJsonList(Object? body) {
  if (body is! List) throw const UnknownFailure();
  return body.map(requireJsonObject).toList(growable: false);
}
