// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Router unique de l'appli.
///
/// Note pédagogique : avec GetX on aurait des `GetMiddleware` par route. Ici
/// une seule fonction `redirect` décide pour toutes les routes, et le router
/// se réévalue tout seul quand la session ou la phase de l'événement change
/// (`refreshListenable`).

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Router unique de l'appli.
///
/// Note pédagogique : avec GetX on aurait des `GetMiddleware` par route. Ici
/// une seule fonction `redirect` décide pour toutes les routes, et le router
/// se réévalue tout seul quand la session ou la phase de l'événement change
/// (`refreshListenable`).

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Router unique de l'appli.
  ///
  /// Note pédagogique : avec GetX on aurait des `GetMiddleware` par route. Ici
  /// une seule fonction `redirect` décide pour toutes les routes, et le router
  /// se réévalue tout seul quand la session ou la phase de l'événement change
  /// (`refreshListenable`).
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'a53f6e7c6f4268eaa9f5bd68e904e2058fbcd556';
