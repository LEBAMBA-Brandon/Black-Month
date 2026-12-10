import 'package:dio/dio.dart';

import '../errors/app_failure.dart';
import '../errors/failure_mapper.dart';
import 'access_token_store.dart';
import 'token_refresher.dart';

/// Ajoute `Authorization: Bearer <jeton>` et, sur un 401, rafraîchit le jeton
/// une fois puis rejoue la requête d'origine.
///
/// Note pédagogique : c'est l'équivalent Dart d'un middleware Laravel
/// `auth:sanctum` côté client. Les écrans n'ont jamais à penser au jeton.
/// Envoie la langue choisie (`Accept-Language`) : le serveur répond alors
/// ses messages d'erreur dans cette langue.
class LanguageInterceptor extends Interceptor {
  LanguageInterceptor(this._languageCode);

  final String Function() _languageCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _languageCode();
    handler.next(options);
  }
}

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokenStore,
    required this._refresher,
    required this._sessionEvents,
  });

  final Dio _dio;
  final AccessTokenStore _tokenStore;
  final TokenRefresher _refresher;
  final SessionEvents _sessionEvents;

  static const String _retriedKey = 'auth_retried';

  /// Routes où un 401 signifie « mauvais identifiants », pas « jeton expiré ».
  static const Set<String> _publicAuthPaths = <String>{
    '/auth/login',
    '/auth/register',
    '/auth/verify-email',
    '/auth/resend-code',
    '/auth/refresh',
    '/auth/forgot-password',
    '/auth/reset-password',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String? token = _tokenStore.token;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;
    final bool isUnauthorized = err.response?.statusCode == 401;
    final bool alreadyRetried = request.extra[_retriedKey] == true;

    if (!isUnauthorized ||
        alreadyRetried ||
        _publicAuthPaths.contains(request.path)) {
      handler.next(err);
      return;
    }

    try {
      final String token = await _refresher.refresh();
      request.extra[_retriedKey] = true;
      request.headers['Authorization'] = 'Bearer $token';
      final Response<Object?> retried = await _dio.fetch<Object?>(request);
      handler.resolve(retried);
    } on AppFailure catch (failure) {
      if (failure is UnauthenticatedFailure) {
        _sessionEvents.emit(SessionEvent.expired);
      }
      handler.next(err.copyWith(error: failure));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}

/// Convertit toute erreur Dio en [AppFailure] (placée dans `error`), pour que
/// les DataSources n'aient qu'un seul type d'erreur à gérer.
class ErrorMappingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err.copyWith(error: mapDioException(err)));
  }
}
