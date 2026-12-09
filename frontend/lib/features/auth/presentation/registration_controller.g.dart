// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'registration_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Horloge injectable (tests du délai de renvoi du code).

@ProviderFor(registrationClock)
final registrationClockProvider = RegistrationClockProvider._();

/// Horloge injectable (tests du délai de renvoi du code).

final class RegistrationClockProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// Horloge injectable (tests du délai de renvoi du code).
  RegistrationClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'registrationClockProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$registrationClockHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return registrationClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$registrationClockHash() => r'3ed3dc5a092caf8ff1a685aeb7add3166bdeb2fa';

/// Logique du parcours d'inscription. L'UI ne fait qu'afficher [state].
///
/// Note pédagogique : en Laravel, ce serait un contrôleur avec plusieurs
/// actions (`store`, `verify`, `resend`). Ici, un `Notifier` regroupe ces
/// actions ET l'état de l'écran ; les widgets n'ont aucune logique métier.

@ProviderFor(RegistrationController)
final registrationControllerProvider = RegistrationControllerProvider._();

/// Logique du parcours d'inscription. L'UI ne fait qu'afficher [state].
///
/// Note pédagogique : en Laravel, ce serait un contrôleur avec plusieurs
/// actions (`store`, `verify`, `resend`). Ici, un `Notifier` regroupe ces
/// actions ET l'état de l'écran ; les widgets n'ont aucune logique métier.
final class RegistrationControllerProvider
    extends $NotifierProvider<RegistrationController, RegistrationState> {
  /// Logique du parcours d'inscription. L'UI ne fait qu'afficher [state].
  ///
  /// Note pédagogique : en Laravel, ce serait un contrôleur avec plusieurs
  /// actions (`store`, `verify`, `resend`). Ici, un `Notifier` regroupe ces
  /// actions ET l'état de l'écran ; les widgets n'ont aucune logique métier.
  RegistrationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'registrationControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$registrationControllerHash();

  @$internal
  @override
  RegistrationController create() => RegistrationController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RegistrationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RegistrationState>(value),
    );
  }
}

String _$registrationControllerHash() =>
    r'ca67c07924267470146b6de61e77c2f68832e7cb';

/// Logique du parcours d'inscription. L'UI ne fait qu'afficher [state].
///
/// Note pédagogique : en Laravel, ce serait un contrôleur avec plusieurs
/// actions (`store`, `verify`, `resend`). Ici, un `Notifier` regroupe ces
/// actions ET l'état de l'écran ; les widgets n'ont aucune logique métier.

abstract class _$RegistrationController extends $Notifier<RegistrationState> {
  RegistrationState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RegistrationState, RegistrationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RegistrationState, RegistrationState>,
              RegistrationState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
