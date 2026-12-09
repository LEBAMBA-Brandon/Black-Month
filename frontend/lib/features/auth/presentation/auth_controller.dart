import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/access_token_store.dart';
import '../../../core/network/network_providers.dart';
import '../data/auth_repository_impl.dart';
import '../domain/auth_user.dart';

part 'auth_controller.g.dart';

/// Session courante : `AsyncLoading` au démarrage, puis l'utilisateur
/// connecté ou `null`.
///
/// Note pédagogique : en GetX on aurait un `AuthService` avec
/// `Rxn<User> user`. Ici, `AsyncValue<AuthUser?>` porte en plus l'état de
/// chargement et l'erreur : l'UI ne peut pas oublier un cas.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<AuthUser?> build() async {
    // La couche réseau signale une session expirée (refresh refusé).
    final StreamSubscription<SessionEvent> sub = ref
        .watch(sessionEventsProvider)
        .stream
        .listen((SessionEvent event) {
          if (event == SessionEvent.expired) {
            state = const AsyncData<AuthUser?>(null);
          }
        });
    ref.onDispose(sub.cancel);
    return ref.watch(authRepositoryProvider).restoreSession();
  }

  /// Appelé par l'écran de connexion après succès.
  void setUser(AuthUser user) => state = AsyncData<AuthUser?>(user);

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData<AuthUser?>(null);
  }

  /// Nouvel essai après une erreur au démarrage.
  Future<void> retry() async {
    state = const AsyncLoading<AuthUser?>();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).restoreSession(),
    );
  }
}
