// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(syncQueue)
final syncQueueProvider = SyncQueueProvider._();

final class SyncQueueProvider
    extends $FunctionalProvider<SyncQueue, SyncQueue, SyncQueue>
    with $Provider<SyncQueue> {
  SyncQueueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncQueueProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncQueueHash();

  @$internal
  @override
  $ProviderElement<SyncQueue> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncQueue create(Ref ref) {
    return syncQueue(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncQueue value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncQueue>(value),
    );
  }
}

String _$syncQueueHash() => r'661d454a5891c8e35feafc1c6e5877edf98a01ff';

@ProviderFor(syncApi)
final syncApiProvider = SyncApiProvider._();

final class SyncApiProvider
    extends $FunctionalProvider<SyncApi, SyncApi, SyncApi>
    with $Provider<SyncApi> {
  SyncApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncApiHash();

  @$internal
  @override
  $ProviderElement<SyncApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncApi create(Ref ref) {
    return syncApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncApi>(value),
    );
  }
}

String _$syncApiHash() => r'01ea9162fe5d22b0a95660400ded9666cd917934';

@ProviderFor(syncService)
final syncServiceProvider = SyncServiceProvider._();

final class SyncServiceProvider
    extends $FunctionalProvider<SyncService, SyncService, SyncService>
    with $Provider<SyncService> {
  SyncServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncServiceHash();

  @$internal
  @override
  $ProviderElement<SyncService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncService create(Ref ref) {
    return syncService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncService>(value),
    );
  }
}

String _$syncServiceHash() => r'dc3c47c04c73a2104866f165b47074c95b688924';

/// Orchestration de la synchro : met en file, vide dès que le réseau revient,
/// réessaie avec une attente qui double (2 s, 4 s, 8 s... jusqu'à 60 s).
///
/// Note pédagogique : en GetX ce serait un `GetxService` permanent. Ici c'est
/// un `Notifier` `keepAlive` : il vit tout le temps de l'appli et l'UI ne
/// fait que lire son état avec `ref.watch(syncControllerProvider)`.

@ProviderFor(SyncController)
final syncControllerProvider = SyncControllerProvider._();

/// Orchestration de la synchro : met en file, vide dès que le réseau revient,
/// réessaie avec une attente qui double (2 s, 4 s, 8 s... jusqu'à 60 s).
///
/// Note pédagogique : en GetX ce serait un `GetxService` permanent. Ici c'est
/// un `Notifier` `keepAlive` : il vit tout le temps de l'appli et l'UI ne
/// fait que lire son état avec `ref.watch(syncControllerProvider)`.
final class SyncControllerProvider
    extends $NotifierProvider<SyncController, SyncState> {
  /// Orchestration de la synchro : met en file, vide dès que le réseau revient,
  /// réessaie avec une attente qui double (2 s, 4 s, 8 s... jusqu'à 60 s).
  ///
  /// Note pédagogique : en GetX ce serait un `GetxService` permanent. Ici c'est
  /// un `Notifier` `keepAlive` : il vit tout le temps de l'appli et l'UI ne
  /// fait que lire son état avec `ref.watch(syncControllerProvider)`.
  SyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncControllerHash();

  @$internal
  @override
  SyncController create() => SyncController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncState>(value),
    );
  }
}

String _$syncControllerHash() => r'1d0b02de124634411cb38ab3d857053bc2a99741';

/// Orchestration de la synchro : met en file, vide dès que le réseau revient,
/// réessaie avec une attente qui double (2 s, 4 s, 8 s... jusqu'à 60 s).
///
/// Note pédagogique : en GetX ce serait un `GetxService` permanent. Ici c'est
/// un `Notifier` `keepAlive` : il vit tout le temps de l'appli et l'UI ne
/// fait que lire son état avec `ref.watch(syncControllerProvider)`.

abstract class _$SyncController extends $Notifier<SyncState> {
  SyncState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SyncState, SyncState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SyncState, SyncState>,
              SyncState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
