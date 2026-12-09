import 'package:black_month/features/waiting_room/domain/event_status.dart';
import 'package:test/test.dart';

void main() {
  group('computeClockOffset', () {
    test('téléphone en retard de 5 min : décalage positif de 5 min', () {
      final DateTime sent = DateTime.utc(2027, 2, 20, 9, 55, 0);
      final DateTime received = sent.add(const Duration(milliseconds: 200));
      final DateTime server = DateTime.utc(2027, 2, 20, 10, 0, 0, 100);

      expect(
        computeClockOffset(
          serverTime: server,
          requestSentAt: sent,
          responseReceivedAt: received,
        ),
        const Duration(minutes: 5),
      );
    });
  });

  group('EventStatus', () {
    final DateTime opensAt = DateTime.utc(2027, 2, 20, 10);
    EventStatus status(Duration offset) => EventStatus(
      phase: EventPhase.waiting,
      opensAt: opensAt,
      closesAt: opensAt.add(const Duration(hours: 4)),
      seatsRemaining: 42,
      registrationOpen: true,
      clockOffset: offset,
      fetchedAt: DateTime.utc(2027, 2, 20, 9),
    );

    test('le compte à rebours suit l\'heure serveur, pas celle du téléphone', () {
      // Le téléphone affiche 9 h 50 mais il retarde de 5 min : il reste 5 min.
      final DateTime phoneNow = DateTime.utc(2027, 2, 20, 9, 50);

      expect(
        status(const Duration(minutes: 5)).remainingUntilOpening(phoneNow),
        const Duration(minutes: 5),
      );
    });

    test('jamais de temps négatif après l\'heure', () {
      expect(
        status(Duration.zero).remainingUntilOpening(DateTime.utc(2027, 2, 21)),
        Duration.zero,
      );
    });
  });

  test('splitCountdown découpe en jours, heures, minutes, secondes', () {
    expect(
      splitCountdown(const Duration(days: 2, hours: 3, minutes: 4, seconds: 5)),
      (days: 2, hours: 3, minutes: 4, seconds: 5),
    );
  });
}
