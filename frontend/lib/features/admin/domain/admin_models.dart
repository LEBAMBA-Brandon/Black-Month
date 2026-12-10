import '../../../core/l10n/localized_text.dart';
import '../../waiting_room/domain/event_status.dart';

/// État de l'événement vu par l'admin.
final class AdminEvent {
  const AdminEvent({
    required this.phase,
    required this.manualPhase,
    required this.opensAt,
    required this.closesAt,
    required this.serverTime,
    required this.seatsRemaining,
    required this.capacity,
    required this.registrationOpen,
    required this.name,
    required this.venue,
  });

  final EventPhase phase;

  /// Phase forcée par l'admin, ou `null` si le calendrier décide.
  final EventPhase? manualPhase;
  final DateTime opensAt;
  final DateTime closesAt;
  final DateTime serverTime;
  final int seatsRemaining;
  final int capacity;
  final bool registrationOpen;
  final String name;
  final String venue;

  int get seatsTaken => capacity - seatsRemaining;
}

final class AdminGameStats {
  const AdminGameStats({
    required this.code,
    required this.title,
    required this.plays,
    required this.bestScore,
    required this.averageScore,
  });

  final String code;
  final LocalizedText title;
  final int plays;
  final int bestScore;
  final int averageScore;
}

final class HardQuestion {
  const HardQuestion({
    required this.prompt,
    required this.answers,
    required this.successRate,
  });

  final LocalizedText prompt;
  final int answers;
  final int successRate;
}

final class DailyCount {
  const DailyCount({required this.day, required this.count});

  final DateTime day;
  final int count;
}

final class AdminDashboard {
  const AdminDashboard({
    required this.event,
    required this.verified,
    required this.pending,
    required this.waitlisted,
    required this.disabled,
    required this.sessions,
    required this.players,
    required this.averageScore,
    required this.playTime,
    required this.answers,
    required this.accuracy,
    required this.perGame,
    required this.hardestQuestions,
    required this.registrations,
  });

  final AdminEvent event;
  final int verified;
  final int pending;
  final int waitlisted;
  final int disabled;
  final int sessions;
  final int players;
  final int averageScore;
  final Duration playTime;
  final int answers;
  final int accuracy;
  final List<AdminGameStats> perGame;
  final List<HardQuestion> hardestQuestions;
  final List<DailyCount> registrations;
}

/// Statuts filtrables dans la liste des participants.
enum ParticipantStatus {
  verified,
  pending,
  waitlisted,
  disabled;

  static ParticipantStatus fromApi(String value) =>
      ParticipantStatus.values.firstWhere(
        (ParticipantStatus s) => s.name == value,
        orElse: () => pending,
      );
}

final class Participant {
  const Participant({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.emailMasked,
    required this.status,
    required this.organization,
    required this.seat,
    required this.ticketNumber,
    required this.plays,
    required this.bestScore,
    required this.playTime,
    required this.registeredAt,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String emailMasked;
  final ParticipantStatus status;
  final String? organization;
  final int? seat;
  final String? ticketNumber;
  final int plays;
  final int bestScore;
  final Duration playTime;
  final DateTime? registeredAt;
}

final class ParticipantPage {
  const ParticipantPage({
    required this.items,
    required this.page,
    required this.lastPage,
    required this.total,
  });

  final List<Participant> items;
  final int page;
  final int lastPage;
  final int total;
}

/// Critères de la liste (clé du provider « family »).
final class ParticipantQuery {
  const ParticipantQuery({this.search = '', this.status, this.page = 1});

  final String search;
  final ParticipantStatus? status;
  final int page;

  ParticipantQuery copyWith({
    String? search,
    ParticipantStatus? status,
    bool clearStatus = false,
    int? page,
  }) => ParticipantQuery(
    search: search ?? this.search,
    status: clearStatus ? null : (status ?? this.status),
    page: page ?? this.page,
  );

  @override
  bool operator ==(Object other) =>
      other is ParticipantQuery &&
      other.search == search &&
      other.status == status &&
      other.page == page;

  @override
  int get hashCode => Object.hash(search, status, page);
}
