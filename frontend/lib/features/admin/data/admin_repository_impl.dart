import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/l10n/localized_text.dart';
import '../../waiting_room/domain/event_status.dart';
import '../domain/admin_models.dart';
import '../domain/admin_repository.dart';

part 'admin_repository_impl.g.dart';

/// Implémentation REST du back-office (`/api/v1/admin/*`).
class AdminRepositoryImpl implements AdminRepository {
  const AdminRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<AdminDashboard> fetchDashboard() => guardApiCall(() async {
    final Response<Object?> r = await _dio.get<Object?>('/admin/dashboard');
    return parseDashboard(JsonReader(requireJsonObject(r.data)));
  });

  @override
  Future<ParticipantPage> fetchParticipants(ParticipantQuery query) =>
      guardApiCall(() async {
        final Response<Object?> r = await _dio.get<Object?>(
          '/admin/participants',
          queryParameters: <String, Object?>{
            'page': query.page,
            if (query.search.trim().isNotEmpty) 'q': query.search.trim(),
            if (query.status != null) 'status': query.status!.name,
          },
        );
        final JsonReader json = JsonReader(requireJsonObject(r.data));
        final JsonReader meta = json.object('meta');
        return ParticipantPage(
          items: <Participant>[
            for (final JsonReader p in json.objects('data'))
              Participant(
                id: p.str('id'),
                firstName: p.str('first_name'),
                lastName: p.str('last_name'),
                emailMasked: p.str('email_masked'),
                status: ParticipantStatus.fromApi(p.str('status')),
                organization: p.strOrNull('organization'),
                seat: p.integerOrNull('seat'),
                ticketNumber: p.strOrNull('ticket_number'),
                plays: p.integer('plays'),
                bestScore: p.integer('best_score'),
                playTime: Duration(milliseconds: p.integer('play_time_ms')),
                registeredAt: p.dateTimeOrNull('registered_at'),
              ),
          ],
          page: meta.integer('page'),
          lastPage: meta.integer('last_page'),
          total: meta.integer('total'),
        );
      });

  @override
  Future<void> setManualPhase(EventPhase? phase) => guardApiCall(
    () => _dio.patch<Object?>(
      '/admin/event',
      data: <String, Object?>{'manual_state': phase?.name},
    ),
  );

  @override
  Future<void> setRegistrationOpen({required bool open}) => guardApiCall(
    () => _dio.patch<Object?>(
      '/admin/event',
      data: <String, Object?>{'registration_open': open},
    ),
  );

  @override
  Future<void> startDemo({required int minutes}) => guardApiCall(
    () => _dio.post<Object?>(
      '/admin/event/demo',
      data: <String, Object?>{'minutes': minutes},
    ),
  );
}

/// Lecture du tableau de bord (fonction publique : testée seule).
AdminDashboard parseDashboard(JsonReader json) {
  final JsonReader e = json.object('event');
  final JsonReader p = json.object('participants');
  final JsonReader g = json.object('games');
  final String? manual = e.strOrNull('manual_state');
  return AdminDashboard(
    event: AdminEvent(
      phase: EventPhase.fromApi(e.str('state')),
      manualPhase: manual == null ? null : EventPhase.fromApi(manual),
      opensAt: e.dateTime('opens_at'),
      closesAt: e.dateTime('closes_at'),
      serverTime: e.dateTime('server_time'),
      seatsRemaining: e.integer('seats_remaining'),
      capacity: e.integer('capacity'),
      registrationOpen: e.boolean('registration_open'),
      name: e.str('name'),
      venue: e.strOrNull('venue') ?? '',
    ),
    verified: p.integer('verified'),
    pending: p.integer('pending'),
    waitlisted: p.integer('waitlisted'),
    disabled: p.integer('disabled'),
    sessions: g.integer('sessions'),
    players: g.integer('players'),
    averageScore: g.integer('average_score'),
    playTime: Duration(milliseconds: g.integer('play_time_ms')),
    answers: g.integer('answers'),
    accuracy: g.integer('accuracy'),
    perGame: <AdminGameStats>[
      for (final JsonReader x in g.objects('per_game'))
        AdminGameStats(
          code: x.str('code'),
          title: LocalizedText.fromJson(x.object('title')),
          plays: x.integer('plays'),
          bestScore: x.integer('best_score'),
          averageScore: x.integer('average_score'),
        ),
    ],
    hardestQuestions: <HardQuestion>[
      for (final JsonReader x in g.objects('hardest_questions'))
        HardQuestion(
          prompt: LocalizedText.fromJson(x.object('prompt')),
          answers: x.integer('answers'),
          successRate: x.integer('success_rate'),
        ),
    ],
    registrations: <DailyCount>[
      for (final JsonReader x in json.objects('registrations_last_7_days'))
        DailyCount(
          day: DateTime.parse(x.str('day')),
          count: x.integer('count'),
        ),
    ],
  );
}

@Riverpod(keepAlive: true)
AdminRepository adminRepository(Ref ref) =>
    AdminRepositoryImpl(ref.watch(dioProvider));
