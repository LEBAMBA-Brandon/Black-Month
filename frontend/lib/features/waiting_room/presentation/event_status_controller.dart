import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_failure.dart';
import '../data/event_repository_impl.dart';
import '../domain/event_status.dart';

part 'event_status_controller.g.dart';

/// État de l'événement, relu toutes les [AppConfig.eventStatusPollInterval]
/// (F-18 : un changement de l'admin est visible en moins de 30 s), et
/// redemandé pile à l'ouverture et à la clôture (F-17).
///
/// Note pédagogique : `AsyncNotifier` = un controller GetX + son état de
/// chargement/erreur en un seul objet. `build()` est l'équivalent de
/// `onInit()`, et `ref.onDispose` celui de `onClose()`.
@Riverpod(keepAlive: true)
class EventStatusController extends _$EventStatusController {
  Timer? _pollTimer;
  Timer? _boundaryTimer;

  @override
  Future<EventStatus> build() async {
    ref.onDispose(() {
      _pollTimer?.cancel();
      _boundaryTimer?.cancel();
    });
    _pollTimer = Timer.periodic(
      AppConfig.eventStatusPollInterval,
      (_) => unawaited(refreshSilently()),
    );
    final EventStatus status = await ref
        .read(eventRepositoryProvider)
        .fetchStatus();
    _scheduleBoundary(status);
    return status;
  }

  /// Relit l'état sans passer par l'écran de chargement : en cas d'erreur,
  /// on garde la dernière valeur affichée.
  Future<void> refreshSilently() async {
    try {
      final EventStatus status = await ref
          .read(eventRepositoryProvider)
          .fetchStatus();
      state = AsyncData<EventStatus>(status);
      _scheduleBoundary(status);
    } on AppFailure catch (failure, stackTrace) {
      // Aucune valeur précédente : on expose l'erreur pour proposer un réessai.
      if (!state.hasValue) {
        state = AsyncError<EventStatus>(failure, stackTrace);
      }
    }
  }

  /// Programme une relecture à l'ouverture ou à la clôture, pour basculer
  /// d'écran sans rechargement manuel. Le serveur reste seul juge : à zéro, on
  /// lui redemande l'état au lieu de décider côté client.
  void _scheduleBoundary(EventStatus status) {
    _boundaryTimer?.cancel();
    final DateTime now = DateTime.now();
    final Duration next = switch (status.phase) {
      EventPhase.waiting => status.remainingUntilOpening(now),
      EventPhase.open => status.remainingUntilClosing(now),
      EventPhase.closed => Duration.zero,
    };
    if (status.phase == EventPhase.closed || next == Duration.zero) return;
    // +300 ms : on interroge le serveur juste après l'heure, pas juste avant.
    _boundaryTimer = Timer(
      next + const Duration(milliseconds: 300),
      () => unawaited(refreshSilently()),
    );
  }
}

/// Phase courante, ou `null` tant qu'elle n'est pas connue. Utilisé par le
/// router pour choisir entre salle d'attente et jeux.
@Riverpod(keepAlive: true)
EventPhase? currentEventPhase(Ref ref) =>
    ref.watch(eventStatusControllerProvider).value?.phase;

/// Temps restant avant l'ouverture, recalculé chaque seconde avec le
/// décalage d'horloge du serveur.
@riverpod
Stream<Duration> openingCountdown(Ref ref) async* {
  final EventStatus? status = ref.watch(eventStatusControllerProvider).value;
  if (status == null) return;
  yield status.remainingUntilOpening(DateTime.now());
  yield* Stream<Duration>.periodic(
    const Duration(seconds: 1),
    (_) => status.remainingUntilOpening(DateTime.now()),
  );
}
