// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Session courante : `AsyncLoading` au démarrage, puis l'utilisateur
/// connecté ou `null`.
///
/// Note pédagogique : en GetX on aurait un `AuthService` avec
/// `Rxn<User> user`. Ici, `AsyncValue<AuthUser?>` porte en plus l'état de
/// chargement et l'erreur : l'UI ne peut pas oublier un cas.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Session courante : `AsyncLoading` au démarrage, puis l'utilisateur
/// connecté ou `null`.
///
/// Note pédagogique : en GetX on aurait un `AuthService` avec
/// `Rxn<User> user`. Ici, `AsyncValue<AuthUser?>` porte en plus l'état de
/// chargement et l'erreur : l'UI ne peut pas oublier un cas.
final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, AuthUser?> {
  /// Session courante : `AsyncLoading` au démarrage, puis l'utilisateur
  /// connecté ou `null`.
  ///
  /// Note pédagogique : en GetX on aurait un `AuthService` avec
  /// `Rxn<User> user`. Ici, `AsyncValue<AuthUser?>` porte en plus l'état de
  /// chargement et l'erreur : l'UI ne peut pas oublier un cas.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'35ad2ff16b7d1b48e22ed94c4d8b3b3aeac1bde0';

/// Session courante : `AsyncLoading` au démarrage, puis l'utilisateur
/// connecté ou `null`.
///
/// Note pédagogique : en GetX on aurait un `AuthService` avec
/// `Rxn<User> user`. Ici, `AsyncValue<AuthUser?>` porte en plus l'état de
/// chargement et l'erreur : l'UI ne peut pas oublier un cas.

abstract class _$AuthController extends $AsyncNotifier<AuthUser?> {
  FutureOr<AuthUser?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuthUser?>, AuthUser?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthUser?>, AuthUser?>,
              AsyncValue<AuthUser?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
