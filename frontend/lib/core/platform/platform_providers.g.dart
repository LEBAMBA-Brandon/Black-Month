// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// État de la connexion selon le navigateur. `navigator.onLine` peut se
/// tromper (Wi-Fi sans Internet) : la vraie preuve reste une requête réussie,
/// c'est pourquoi la file de synchro réessaie aussi d'elle-même.

@ProviderFor(NetworkStatus)
final networkStatusProvider = NetworkStatusProvider._();

/// État de la connexion selon le navigateur. `navigator.onLine` peut se
/// tromper (Wi-Fi sans Internet) : la vraie preuve reste une requête réussie,
/// c'est pourquoi la file de synchro réessaie aussi d'elle-même.
final class NetworkStatusProvider
    extends $NotifierProvider<NetworkStatus, bool> {
  /// État de la connexion selon le navigateur. `navigator.onLine` peut se
  /// tromper (Wi-Fi sans Internet) : la vraie preuve reste une requête réussie,
  /// c'est pourquoi la file de synchro réessaie aussi d'elle-même.
  NetworkStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkStatusHash();

  @$internal
  @override
  NetworkStatus create() => NetworkStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$networkStatusHash() => r'c1e8307ee533aac00356c7bdb78a9677ee94b16e';

/// État de la connexion selon le navigateur. `navigator.onLine` peut se
/// tromper (Wi-Fi sans Internet) : la vraie preuve reste une requête réussie,
/// c'est pourquoi la file de synchro réessaie aussi d'elle-même.

abstract class _$NetworkStatus extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Vrai quand une nouvelle version de l'appli est prête (bouton « Mettre à jour »).

@ProviderFor(AppUpdate)
final appUpdateProvider = AppUpdateProvider._();

/// Vrai quand une nouvelle version de l'appli est prête (bouton « Mettre à jour »).
final class AppUpdateProvider extends $NotifierProvider<AppUpdate, bool> {
  /// Vrai quand une nouvelle version de l'appli est prête (bouton « Mettre à jour »).
  AppUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateHash();

  @$internal
  @override
  AppUpdate create() => AppUpdate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$appUpdateHash() => r'784e37b827872a5c088b15063981ffda7c41035b';

/// Vrai quand une nouvelle version de l'appli est prête (bouton « Mettre à jour »).

abstract class _$AppUpdate extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
