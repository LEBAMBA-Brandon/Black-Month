// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Préférences lues au démarrage, injectées par `main.dart`.

@ProviderFor(initialPreferences)
final initialPreferencesProvider = InitialPreferencesProvider._();

/// Préférences lues au démarrage, injectées par `main.dart`.

final class InitialPreferencesProvider
    extends $FunctionalProvider<AppPreferences, AppPreferences, AppPreferences>
    with $Provider<AppPreferences> {
  /// Préférences lues au démarrage, injectées par `main.dart`.
  InitialPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialPreferencesHash();

  @$internal
  @override
  $ProviderElement<AppPreferences> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppPreferences create(Ref ref) {
    return initialPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppPreferences>(value),
    );
  }
}

String _$initialPreferencesHash() =>
    r'1823e71ab405740686980c3fdd4af1bcc2a1be10';

@ProviderFor(preferencesStore)
final preferencesStoreProvider = PreferencesStoreProvider._();

final class PreferencesStoreProvider
    extends
        $FunctionalProvider<
          PreferencesStore,
          PreferencesStore,
          PreferencesStore
        >
    with $Provider<PreferencesStore> {
  PreferencesStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferencesStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferencesStoreHash();

  @$internal
  @override
  $ProviderElement<PreferencesStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PreferencesStore create(Ref ref) {
    return preferencesStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreferencesStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreferencesStore>(value),
    );
  }
}

String _$preferencesStoreHash() => r'457bb63b0799034c9fd7aa629157a83441f1fb4d';

/// Langue, thème et intro vue.
///
/// Note pédagogique : un `Notifier` synchrone, comme un `GetxController`
/// avec des `.obs` ; mais l'état est UN objet immuable remplacé en entier
/// (`state = state.copyWith(...)`), ce qui rend chaque changement traçable.

@ProviderFor(PreferencesController)
final preferencesControllerProvider = PreferencesControllerProvider._();

/// Langue, thème et intro vue.
///
/// Note pédagogique : un `Notifier` synchrone, comme un `GetxController`
/// avec des `.obs` ; mais l'état est UN objet immuable remplacé en entier
/// (`state = state.copyWith(...)`), ce qui rend chaque changement traçable.
final class PreferencesControllerProvider
    extends $NotifierProvider<PreferencesController, AppPreferences> {
  /// Langue, thème et intro vue.
  ///
  /// Note pédagogique : un `Notifier` synchrone, comme un `GetxController`
  /// avec des `.obs` ; mais l'état est UN objet immuable remplacé en entier
  /// (`state = state.copyWith(...)`), ce qui rend chaque changement traçable.
  PreferencesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferencesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferencesControllerHash();

  @$internal
  @override
  PreferencesController create() => PreferencesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppPreferences>(value),
    );
  }
}

String _$preferencesControllerHash() =>
    r'a122752c3793a2577f4acfdb433621126e99e0d3';

/// Langue, thème et intro vue.
///
/// Note pédagogique : un `Notifier` synchrone, comme un `GetxController`
/// avec des `.obs` ; mais l'état est UN objet immuable remplacé en entier
/// (`state = state.copyWith(...)`), ce qui rend chaque changement traçable.

abstract class _$PreferencesController extends $Notifier<AppPreferences> {
  AppPreferences build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppPreferences, AppPreferences>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppPreferences, AppPreferences>,
              AppPreferences,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
