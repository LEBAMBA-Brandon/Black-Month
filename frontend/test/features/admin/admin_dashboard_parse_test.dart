import 'package:black_month/core/l10n/app_language.dart';
import 'package:black_month/core/network/json_reader.dart';
import 'package:black_month/features/admin/data/admin_repository_impl.dart';
import 'package:black_month/features/admin/domain/admin_models.dart';
import 'package:black_month/features/waiting_room/domain/event_status.dart';
import 'package:test/test.dart';

void main() {
  test('lit le tableau de bord renvoyé par /admin/dashboard', () {
    final AdminDashboard d = parseDashboard(
      JsonReader(<String, Object?>{
        'event': <String, Object?>{
          'state': 'waiting',
          'manual_state': null,
          'opens_at': '2026-12-10T10:10:00Z',
          'closes_at': '2026-12-10T12:10:00Z',
          'server_time': '2026-12-10T10:00:00Z',
          'seats_remaining': 276,
          'capacity': 300,
          'registration_open': true,
          'name': 'Black Month Science',
          'venue': null,
        },
        'participants': <String, Object?>{
          'verified': 24,
          'pending': 3,
          'waitlisted': 0,
          'disabled': 1,
        },
        'games': <String, Object?>{
          'sessions': 40,
          'players': 20,
          'average_score': 820,
          'play_time_ms': 3600000,
          'answers': 480,
          'accuracy': 64,
          'per_game': <Object?>[
            <String, Object?>{
              'code': 'quiz',
              'title': <String, Object?>{
                'en': 'Lightning True or False',
                'fr': 'Vrai ou Faux éclair',
              },
              'plays': 25,
              'best_score': 2100,
              'average_score': 900,
            },
          ],
          'hardest_questions': <Object?>[
            <String, Object?>{
              'prompt': <String, Object?>{'en': 'Q?', 'fr': 'Q ?'},
              'answers': 30,
              'success_rate': 21,
            },
          ],
        },
        'registrations_last_7_days': <Object?>[
          <String, Object?>{'day': '2026-12-10', 'count': 5},
        ],
      }),
    );

    expect(d.event.phase, EventPhase.waiting);
    expect(d.event.manualPhase, isNull);
    expect(d.event.seatsTaken, 24);
    expect(d.event.venue, isEmpty);
    expect(d.playTime, const Duration(hours: 1));
    expect(d.perGame.single.title.of(AppLanguage.fr), 'Vrai ou Faux éclair');
    expect(d.hardestQuestions.single.successRate, 21);
    expect(d.registrations.single.count, 5);
  });

  test('ParticipantQuery sert de clé : deux requêtes égales sont égales', () {
    const ParticipantQuery a = ParticipantQuery(search: 'awa', page: 2);
    expect(a, const ParticipantQuery(search: 'awa', page: 2));
    expect(a.copyWith(page: 1).page, 1);
    expect(
      a
          .copyWith(status: ParticipantStatus.verified)
          .copyWith(clearStatus: true)
          .status,
      isNull,
    );
  });
}
