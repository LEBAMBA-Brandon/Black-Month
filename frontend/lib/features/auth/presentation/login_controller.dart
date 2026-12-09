import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_failure.dart';
import '../data/auth_repository_impl.dart';
import '../domain/auth_user.dart';
import 'auth_controller.dart';

part 'login_controller.g.dart';

/// État du formulaire de connexion : `AsyncData(null)` au repos,
/// `AsyncLoading` pendant l'envoi, `AsyncError(AppFailure)` en cas d'échec.
///
/// Provider auto-libéré (`@riverpod` sans keepAlive) : il disparaît quand on
/// quitte l'écran, comme un controller GetX supprimé avec sa route.
@riverpod
class LoginController extends _$LoginController {
  @override
  Future<void> build() async {}

  Future<void> submit({required String email, required String password}) async {
    state = const AsyncLoading<void>();
    try {
      final AuthUser user = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      ref.read(authControllerProvider.notifier).setUser(user);
      if (ref.mounted) state = const AsyncData<void>(null);
    } on AppFailure catch (failure, stackTrace) {
      if (ref.mounted) state = AsyncError<void>(failure, stackTrace);
    }
  }
}
