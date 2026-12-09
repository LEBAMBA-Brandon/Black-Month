import 'package:dio/dio.dart';

import '../../../core/network/access_token_store.dart';
import '../../../core/network/api_call.dart';
import '../../../core/network/token_refresher.dart';
import '../../../core/storage/local_database.dart';
import 'auth_dtos.dart';

/// Appels HTTP d'authentification. Ne lève que des `AppFailure`.
class AuthRemoteDataSource {
  AuthRemoteDataSource({
    required this._dio,
    required this._refresher,
    required this._tokenStore,
  });

  final Dio _dio;
  final TokenRefresher _refresher;
  final AccessTokenStore _tokenStore;

  Future<void> refreshToken() => guardApiCall(_refresher.refresh);

  Future<void> login(LoginRequestDto request) => guardApiCall(() async {
    final Response<Object?> response = await _dio.post<Object?>(
      '/auth/login',
      data: request.toJson(),
    );
    final AccessTokenDto token = AccessTokenDto.fromJson(
      requireJsonObject(response.data),
    );
    _tokenStore.save(token.accessToken);
  });

  Future<MeDto> fetchMe() => guardApiCall(() async {
    final Response<Object?> response = await _dio.get<Object?>('/me');
    return MeDto.fromJson(requireJsonObject(response.data));
  });

  Future<void> logout() => guardApiCall(() async {
    try {
      await _dio.post<Object?>('/auth/logout');
    } finally {
      _tokenStore.clear();
    }
  });
}

/// Cache local du profil (email déjà masqué, aucune donnée secrète), pour
/// afficher le profil et garder la session hors ligne (section 9.1).
class AuthLocalDataSource {
  AuthLocalDataSource(this._cache);

  final KeyValueCache _cache;
  static const String _userKey = 'auth.user';

  Future<MeDto?> readUser() async {
    final Map<String, Object?>? json = await _cache.read(_userKey);
    if (json == null) return null;
    try {
      return MeDto.fromJson(json);
    } on Object {
      // Cache d'une ancienne version illisible : on l'oublie sans planter.
      await _cache.delete(_userKey);
      return null;
    }
  }

  Future<void> saveUser(MeDto user) => _cache.write(_userKey, user.toJson());

  Future<void> clear() => _cache.delete(_userKey);
}
