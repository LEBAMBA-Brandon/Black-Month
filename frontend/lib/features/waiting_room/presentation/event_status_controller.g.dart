// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_status_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// État de l'événement, relu toutes les [AppConfig.eventStatusPollInterval]
/// (F-18 : un changement de l'admin est visible en moins de 30 s), et
/// redemandé pile à l'ouverture et à la clôture (F-17).
///
/// Note pédagogique : `AsyncNotifier` = un controller GetX + son état de
/// chargement/erreur en un seul objet. `build()` est l'équivalent de
/// `onInit()`, et `ref.onDispose` celui de `onClose()`.

@ProviderFor(EventStatusController)
final eventStatusControllerProvider = EventStatusControllerProvider._();

/// État de l'événement, relu toutes les [AppConfig.eventStatusPollInterval]
/// (F-18 : un changement de l'admin est visible en moins de 30 s), et
/// redemandé pile à l'ouverture et à la clôture (F-17).
///
/// Note pédagogique : `AsyncNotifier` = un controller GetX + son état de
/// chargement/erreur en un seul objet. `build()` est l'équivalent de
/// `onInit()`, et `ref.onDispose` celui de `onClose()`.
final class EventStatusControllerProvider
    extends $AsyncNotifierProvider<EventStatusController, EventStatus> {
  /// État de l'événement, relu toutes les [AppConfig.eventStatusPollInterval]
  /// (F-18 : un changement de l'admin est visible en moins de 30 s), et
  /// redemandé pile à l'ouverture et à la clôture (F-17).
  ///
  /// Note pédagogique : `AsyncNotifier` = un controller GetX + son état de
  /// chargement/erreur en un seul objet. `build()` est l'équivalent de
  /// `onInit()`, et `ref.onDispose` celui de `onClose()`.
  EventStatusControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventStatusControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventStatusControllerHash();

  @$internal
  @override
  EventStatusController create() => EventStatusController();
}

String _$eventStatusControllerHash() =>
    r'2501d23c50cbd13451cc09ecce3e0f40e38604c5';

/// État de l'événement, relu toutes les [AppConfig.eventStatusPollInterval]
/// (F-18 : un changement de l'admin est visible en moins de 30 s), et
/// redemandé pile à l'ouverture et à la clôture (F-17).
///
/// Note pédagogique : `AsyncNotifier` = un controller GetX + son état de
/// chargement/erreur en un seul objet. `build()` est l'équivalent de
/// `onInit()`, et `ref.onDispose` celui de `onClose()`.

abstract class _$EventStatusController extends $AsyncNotifier<EventStatus> {
  FutureOr<EventStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<EventStatus>, EventStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<EventStatus>, EventStatus>,
              AsyncValue<EventStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Phase courante, ou `null` tant qu'elle n'est pas connue. Utilisé par le
/// router pour choisir entre salle d'attente et jeux.

@ProviderFor(currentEventPhase)
final currentEventPhaseProvider = CurrentEventPhaseProvider._();

/// Phase courante, ou `null` tant qu'elle n'est pas connue. Utilisé par le
/// router pour choisir entre salle d'attente et jeux.

final class CurrentEventPhaseProvider
    extends $FunctionalProvider<EventPhase?, EventPhase?, EventPhase?>
    with $Provider<EventPhase?> {
  /// Phase courante, ou `null` tant qu'elle n'est pas connue. Utilisé par le
  /// router pour choisir entre salle d'attente et jeux.
  CurrentEventPhaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentEventPhaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentEventPhaseHash();

  @$internal
  @override
  $ProviderElement<EventPhase?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EventPhase? create(Ref ref) {
    return currentEventPhase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventPhase? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventPhase?>(value),
    );
  }
}

String _$currentEventPhaseHash() => r'f45e264cf233e1101d3c402fb2c1c2c0a02ede22';

/// Temps restant avant l'ouverture, recalculé chaque seconde avec le
/// décalage d'horloge du serveur.

@ProviderFor(openingCountdown)
final openingCountdownProvider = OpeningCountdownProvider._();

/// Temps restant avant l'ouverture, recalculé chaque seconde avec le
/// décalage d'horloge du serveur.

final class OpeningCountdownProvider
    extends
        $FunctionalProvider<AsyncValue<Duration>, Duration, Stream<Duration>>
    with $FutureModifier<Duration>, $StreamProvider<Duration> {
  /// Temps restant avant l'ouverture, recalculé chaque seconde avec le
  /// décalage d'horloge du serveur.
  OpeningCountdownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openingCountdownProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openingCountdownHash();

  @$internal
  @override
  $StreamProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Duration> create(Ref ref) {
    return openingCountdown(ref);
  }
}

String _$openingCountdownHash() => r'a2ac18c4977b3e06cd50eec20ab23e5903747baa';
