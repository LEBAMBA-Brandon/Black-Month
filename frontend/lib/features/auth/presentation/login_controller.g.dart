// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// État du formulaire de connexion : `AsyncData(null)` au repos,
/// `AsyncLoading` pendant l'envoi, `AsyncError(AppFailure)` en cas d'échec.
///
/// Provider auto-libéré (`@riverpod` sans keepAlive) : il disparaît quand on
/// quitte l'écran, comme un controller GetX supprimé avec sa route.

@ProviderFor(LoginController)
final loginControllerProvider = LoginControllerProvider._();

/// État du formulaire de connexion : `AsyncData(null)` au repos,
/// `AsyncLoading` pendant l'envoi, `AsyncError(AppFailure)` en cas d'échec.
///
/// Provider auto-libéré (`@riverpod` sans keepAlive) : il disparaît quand on
/// quitte l'écran, comme un controller GetX supprimé avec sa route.
final class LoginControllerProvider
    extends $AsyncNotifierProvider<LoginController, void> {
  /// État du formulaire de connexion : `AsyncData(null)` au repos,
  /// `AsyncLoading` pendant l'envoi, `AsyncError(AppFailure)` en cas d'échec.
  ///
  /// Provider auto-libéré (`@riverpod` sans keepAlive) : il disparaît quand on
  /// quitte l'écran, comme un controller GetX supprimé avec sa route.
  LoginControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'loginControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$loginControllerHash();

  @$internal
  @override
  LoginController create() => LoginController();
}

String _$loginControllerHash() => r'9b60336e58594f26c1616e8de3f6403ef03e3e69';

/// État du formulaire de connexion : `AsyncData(null)` au repos,
/// `AsyncLoading` pendant l'envoi, `AsyncError(AppFailure)` en cas d'échec.
///
/// Provider auto-libéré (`@riverpod` sans keepAlive) : il disparaît quand on
/// quitte l'écran, comme un controller GetX supprimé avec sa route.

abstract class _$LoginController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
