import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_status.freezed.dart';

/// Les trois états de l'événement (section 5.3). Décidés par le serveur.
enum EventPhase {
  waiting,
  open,
  closed;

  static EventPhase fromApi(String value) => switch (value) {
    'open' => EventPhase.open,
    'closed' => EventPhase.closed,
    _ => EventPhase.waiting,
  };
}

/// État de l'événement, avec le décalage entre l'horloge du téléphone et
/// celle du serveur. Le compte à rebours n'utilise JAMAIS l'heure du
/// téléphone seule (F-16).
@freezed
abstract class EventStatus with _$EventStatus {
  const EventStatus._();

  const factory EventStatus({
    required EventPhase phase,
    required DateTime opensAt,
    required DateTime closesAt,
    required int seatsRemaining,
    required bool registrationOpen,

    /// `heure serveur - heure locale`, mesuré au chargement.
    required Duration clockOffset,

    /// Vrai si la valeur vient du cache local (pas de réseau).
    @Default(false) bool isStale,

    /// Moment (heure locale) où l'état a été reçu.
    required DateTime fetchedAt,
  }) = _EventStatus;

  /// Heure du serveur estimée à partir de l'heure locale.
  DateTime serverNow(DateTime localNow) => localNow.add(clockOffset);

  /// Temps restant avant l'ouverture (zéro si elle est passée).
  Duration remainingUntilOpening(DateTime localNow) =>
      _positive(opensAt.difference(serverNow(localNow)));

  /// Temps restant avant la clôture (zéro si elle est passée).
  Duration remainingUntilClosing(DateTime localNow) =>
      _positive(closesAt.difference(serverNow(localNow)));

  static Duration _positive(Duration d) => d.isNegative ? Duration.zero : d;
}

/// Décalage d'horloge : on suppose que le serveur a répondu au milieu de
/// l'aller-retour réseau (méthode classique type NTP simplifiée).
Duration computeClockOffset({
  required DateTime serverTime,
  required DateTime requestSentAt,
  required DateTime responseReceivedAt,
}) {
  final Duration roundTrip = responseReceivedAt.difference(requestSentAt);
  final DateTime localMidpoint = requestSentAt.add(roundTrip ~/ 2);
  return serverTime.toUtc().difference(localMidpoint.toUtc());
}

/// Découpage en jours / heures / minutes / secondes pour l'affichage (F-15).
typedef CountdownParts = ({int days, int hours, int minutes, int seconds});

CountdownParts splitCountdown(Duration remaining) {
  final int total = remaining.isNegative ? 0 : remaining.inSeconds;
  return (
    days: total ~/ 86400,
    hours: (total % 86400) ~/ 3600,
    minutes: (total % 3600) ~/ 60,
    seconds: total % 60,
  );
}
