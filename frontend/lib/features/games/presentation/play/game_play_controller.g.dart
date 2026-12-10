// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_play_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Déroulé d'une partie de [gameCode].
///
/// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
/// son côté (`markReady` → réponse) et calcule seul le score.
///
/// Note pédagogique : un provider « family » (`build(String gameCode)`) =
/// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
/// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
/// faudrait penser à supprimer soi-même.

@ProviderFor(GamePlayController)
final gamePlayControllerProvider = GamePlayControllerFamily._();

/// Déroulé d'une partie de [gameCode].
///
/// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
/// son côté (`markReady` → réponse) et calcule seul le score.
///
/// Note pédagogique : un provider « family » (`build(String gameCode)`) =
/// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
/// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
/// faudrait penser à supprimer soi-même.
final class GamePlayControllerProvider
    extends $NotifierProvider<GamePlayController, GamePlayState> {
  /// Déroulé d'une partie de [gameCode].
  ///
  /// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
  /// son côté (`markReady` → réponse) et calcule seul le score.
  ///
  /// Note pédagogique : un provider « family » (`build(String gameCode)`) =
  /// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
  /// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
  /// faudrait penser à supprimer soi-même.
  GamePlayControllerProvider._({
    required GamePlayControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'gamePlayControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$gamePlayControllerHash();

  @override
  String toString() {
    return r'gamePlayControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GamePlayController create() => GamePlayController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GamePlayState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GamePlayState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GamePlayControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gamePlayControllerHash() =>
    r'369a6be90490dc3d77a1fe079c36cc8f3a2cdd5d';

/// Déroulé d'une partie de [gameCode].
///
/// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
/// son côté (`markReady` → réponse) et calcule seul le score.
///
/// Note pédagogique : un provider « family » (`build(String gameCode)`) =
/// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
/// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
/// faudrait penser à supprimer soi-même.

final class GamePlayControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          GamePlayController,
          GamePlayState,
          GamePlayState,
          GamePlayState,
          String
        > {
  GamePlayControllerFamily._()
    : super(
        retry: null,
        name: r'gamePlayControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Déroulé d'une partie de [gameCode].
  ///
  /// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
  /// son côté (`markReady` → réponse) et calcule seul le score.
  ///
  /// Note pédagogique : un provider « family » (`build(String gameCode)`) =
  /// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
  /// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
  /// faudrait penser à supprimer soi-même.

  GamePlayControllerProvider call(String gameCode) =>
      GamePlayControllerProvider._(argument: gameCode, from: this);

  @override
  String toString() => r'gamePlayControllerProvider';
}

/// Déroulé d'une partie de [gameCode].
///
/// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
/// son côté (`markReady` → réponse) et calcule seul le score.
///
/// Note pédagogique : un provider « family » (`build(String gameCode)`) =
/// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
/// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
/// faudrait penser à supprimer soi-même.

abstract class _$GamePlayController extends $Notifier<GamePlayState> {
  late final _$args = ref.$arg as String;
  String get gameCode => _$args;

  GamePlayState build(String gameCode);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GamePlayState, GamePlayState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GamePlayState, GamePlayState>,
              GamePlayState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Catalogue des jeux avec les records du joueur.

@ProviderFor(gamesCatalog)
final gamesCatalogProvider = GamesCatalogProvider._();

/// Catalogue des jeux avec les records du joueur.

final class GamesCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GameInfo>>,
          List<GameInfo>,
          FutureOr<List<GameInfo>>
        >
    with $FutureModifier<List<GameInfo>>, $FutureProvider<List<GameInfo>> {
  /// Catalogue des jeux avec les records du joueur.
  GamesCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gamesCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gamesCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<GameInfo>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GameInfo>> create(Ref ref) {
    return gamesCatalog(ref);
  }
}

String _$gamesCatalogHash() => r'b47b322904270551ccc9c630453e08c1387e900d';
