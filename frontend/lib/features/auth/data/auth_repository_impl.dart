import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/storage/local_database.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_data_sources.dart';
import 'auth_dtos.dart';

part 'auth_repository_impl.g.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._remote, required this._local});

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<AuthUser?> restoreSession() async {
    try {
      await _remote.refreshToken();
      final MeDto me = await _remote.fetchMe();
      await _local.saveUser(me);
      return me.toEntity();
    } on UnauthenticatedFailure {
      await _local.clear();
      return null;
    } on AppFailure catch (failure) {
      if (!failure.isRetryable) rethrow;
      // Hors ligne ou serveur en panne : on garde la dernière session connue
      // pour montrer le billet et les fiches sans réseau.
      final MeDto? cached = await _local.readUser();
      return cached?.toEntity();
    }
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    await _remote.login(
      LoginRequestDto(email: email.trim().toLowerCase(), password: password),
    );
    final MeDto me = await _remote.fetchMe();
    await _local.saveUser(me);
    return me.toEntity();
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } on AppFailure {
      // Le serveur est injoignable : la session locale est quand même fermée.
    } finally {
      await _local.clear();
    }
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(
    remote: AuthRemoteDataSource(
      dio: ref.watch(dioProvider),
      refresher: ref.watch(tokenRefresherProvider),
      tokenStore: ref.watch(accessTokenStoreProvider),
    ),
    local: AuthLocalDataSource(ref.watch(keyValueCacheProvider)),
  );
}
