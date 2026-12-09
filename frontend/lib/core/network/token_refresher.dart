import 'dart:async';

import 'package:dio/dio.dart';

import '../errors/app_failure.dart';
import '../errors/failure_mapper.dart';
import 'access_token_store.dart';

/// Demande un nouveau jeton d'accès avec le cookie de rafraîchissement.
///
/// Un seul appel à la fois (« single flight ») : si dix requêtes reçoivent un
/// 401 en même temps, elles attendent toutes le même rafraîchissement. C'est
/// indispensable, car le serveur fait tourner le cookie à chaque usage et
/// révoque toute la famille si un ancien cookie est réutilisé (section 10.2).
class TokenRefresher {
  TokenRefresher({required Dio bareDio, required this._tokenStore})
    : _dio = bareDio;

  /// Client SANS intercepteur d'authentification, pour éviter une boucle.
  final Dio _dio;
  final AccessTokenStore _tokenStore;
  Completer<String>? _inFlight;

  /// Renvoie le nouveau jeton, ou lève [UnauthenticatedFailure] si la session
  /// n'est plus valide, [NetworkFailure] si le réseau est coupé.
  Future<String> refresh() {
    final Completer<String>? current = _inFlight;
    if (current != null) return current.future;

    final Completer<String> completer = Completer<String>();
    _inFlight = completer;
    // Évite une erreur « non gérée » si personne n'attend le résultat.
    completer.future.ignore();
    _doRefresh().then(completer.complete, onError: completer.completeError);
    completer.future.whenComplete(() => _inFlight = null).ignore();
    return completer.future;
  }

  Future<String> _doRefresh() async {
    try {
      final Response<Object?> response = await _dio.post<Object?>(
        '/auth/refresh',
      );
      final Object? body = response.data;
      if (body case {'access_token': final String token}
          when token.isNotEmpty) {
        _tokenStore.save(token);
        return token;
      }
      _tokenStore.clear();
      throw const UnauthenticatedFailure();
    } on DioException catch (e) {
      final AppFailure failure = mapDioException(e);
      // Le réseau coupé ne met pas fin à la session : on garde l'état.
      if (failure is! NetworkFailure && failure is! ServerFailure) {
        _tokenStore.clear();
      }
      // 400/403/404 sur le refresh = cookie absent ou révoqué.
      throw switch (failure) {
        NetworkFailure() || ServerFailure() => failure,
        _ => const UnauthenticatedFailure(),
      };
    }
  }
}
