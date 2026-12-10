// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tableau de bord, rafraîchi toutes les 15 s tant que la page est ouverte,
/// et actions de pilotage de l'événement.
///
/// Note pédagogique : les actions (démo, ouverture…) sont des méthodes du
/// même Notifier ; après chaque action on relit le tableau de bord, comme
/// un `redirect()->back()` Laravel qui recharge la page.

@ProviderFor(AdminDashboardController)
final adminDashboardControllerProvider = AdminDashboardControllerProvider._();

/// Tableau de bord, rafraîchi toutes les 15 s tant que la page est ouverte,
/// et actions de pilotage de l'événement.
///
/// Note pédagogique : les actions (démo, ouverture…) sont des méthodes du
/// même Notifier ; après chaque action on relit le tableau de bord, comme
/// un `redirect()->back()` Laravel qui recharge la page.
final class AdminDashboardControllerProvider
    extends $AsyncNotifierProvider<AdminDashboardController, AdminDashboard> {
  /// Tableau de bord, rafraîchi toutes les 15 s tant que la page est ouverte,
  /// et actions de pilotage de l'événement.
  ///
  /// Note pédagogique : les actions (démo, ouverture…) sont des méthodes du
  /// même Notifier ; après chaque action on relit le tableau de bord, comme
  /// un `redirect()->back()` Laravel qui recharge la page.
  AdminDashboardControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminDashboardControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminDashboardControllerHash();

  @$internal
  @override
  AdminDashboardController create() => AdminDashboardController();
}

String _$adminDashboardControllerHash() =>
    r'1daeaac071298b7ffab119597026f1f675f426da';

/// Tableau de bord, rafraîchi toutes les 15 s tant que la page est ouverte,
/// et actions de pilotage de l'événement.
///
/// Note pédagogique : les actions (démo, ouverture…) sont des méthodes du
/// même Notifier ; après chaque action on relit le tableau de bord, comme
/// un `redirect()->back()` Laravel qui recharge la page.

abstract class _$AdminDashboardController
    extends $AsyncNotifier<AdminDashboard> {
  FutureOr<AdminDashboard> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AdminDashboard>, AdminDashboard>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AdminDashboard>, AdminDashboard>,
              AsyncValue<AdminDashboard>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Une page de la liste des participants.

@ProviderFor(participantsPage)
final participantsPageProvider = ParticipantsPageFamily._();

/// Une page de la liste des participants.

final class ParticipantsPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<ParticipantPage>,
          ParticipantPage,
          FutureOr<ParticipantPage>
        >
    with $FutureModifier<ParticipantPage>, $FutureProvider<ParticipantPage> {
  /// Une page de la liste des participants.
  ParticipantsPageProvider._({
    required ParticipantsPageFamily super.from,
    required ParticipantQuery super.argument,
  }) : super(
         retry: null,
         name: r'participantsPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$participantsPageHash();

  @override
  String toString() {
    return r'participantsPageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ParticipantPage> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ParticipantPage> create(Ref ref) {
    final argument = this.argument as ParticipantQuery;
    return participantsPage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ParticipantsPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$participantsPageHash() => r'0caec6d198be34f71f04feb6b606fea61552384d';

/// Une page de la liste des participants.

final class ParticipantsPageFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<ParticipantPage>, ParticipantQuery> {
  ParticipantsPageFamily._()
    : super(
        retry: null,
        name: r'participantsPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Une page de la liste des participants.

  ParticipantsPageProvider call(ParticipantQuery query) =>
      ParticipantsPageProvider._(argument: query, from: this);

  @override
  String toString() => r'participantsPageProvider';
}
