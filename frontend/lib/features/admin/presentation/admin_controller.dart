import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_failure.dart';
import '../../waiting_room/domain/event_status.dart';
import '../../waiting_room/presentation/event_status_controller.dart';
import '../data/admin_repository_impl.dart';
import '../domain/admin_models.dart';
import '../domain/admin_repository.dart';

part 'admin_controller.g.dart';

/// Tableau de bord, rafraîchi toutes les 15 s tant que la page est ouverte,
/// et actions de pilotage de l'événement.
///
/// Note pédagogique : les actions (démo, ouverture…) sont des méthodes du
/// même Notifier ; après chaque action on relit le tableau de bord, comme
/// un `redirect()->back()` Laravel qui recharge la page.
@riverpod
class AdminDashboardController extends _$AdminDashboardController {
  Timer? _timer;

  AdminRepository get _repository => ref.read(adminRepositoryProvider);

  @override
  Future<AdminDashboard> build() async {
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(refreshSilently()),
    );
    ref.onDispose(() => _timer?.cancel());
    return _repository.fetchDashboard();
  }

  Future<void> refreshSilently() async {
    try {
      final AdminDashboard next = await _repository.fetchDashboard();
      if (ref.mounted) state = AsyncData<AdminDashboard>(next);
    } on AppFailure {
      // On garde l'affichage précédent ; la prochaine relecture réessaiera.
    }
  }

  /// Lance [action] puis relit le tableau de bord et l'état public de
  /// l'événement. Renvoie l'erreur éventuelle pour l'afficher.
  Future<AppFailure?> _run(Future<void> Function() action) async {
    try {
      await action();
      await refreshSilently();
      // La salle d'attente des participants se recale aussi.
      unawaited(
        ref.read(eventStatusControllerProvider.notifier).refreshSilently(),
      );
      return null;
    } on AppFailure catch (failure) {
      return failure;
    }
  }

  Future<AppFailure?> startDemo({int minutes = 10}) =>
      _run(() => _repository.startDemo(minutes: minutes));

  Future<AppFailure?> setManualPhase(EventPhase? phase) =>
      _run(() => _repository.setManualPhase(phase));

  Future<AppFailure?> setRegistrationOpen({required bool open}) =>
      _run(() => _repository.setRegistrationOpen(open: open));
}

/// Une page de la liste des participants.
@riverpod
Future<ParticipantPage> participantsPage(Ref ref, ParticipantQuery query) =>
    ref.watch(adminRepositoryProvider).fetchParticipants(query);
