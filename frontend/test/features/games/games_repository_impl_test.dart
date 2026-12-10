import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/core/l10n/app_language.dart';
import 'package:black_month/core/network/json_reader.dart';
import 'package:black_month/features/games/data/games_remote_data_source.dart';
import 'package:black_month/features/games/data/games_repository_impl.dart';
import 'package:black_month/features/games/domain/game_models.dart';
import 'package:black_month/features/games/domain/player_models.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockGamesRemoteDataSource extends Mock implements GamesRemoteDataSource {}

Map<String, Object?> text(String en, String fr) => <String, Object?>{
  'en': en,
  'fr': fr,
};

void main() {
  late MockGamesRemoteDataSource remote;
  late GamesRepositoryImpl repository;

  setUp(() {
    remote = MockGamesRemoteDataSource();
    repository = GamesRepositoryImpl(remote);
  });

  test('start lit la partie et ses questions bilingues', () async {
    when(() => remote.start('qcm')).thenAnswer(
      (_) async => JsonReader(<String, Object?>{
        'session_id': 's-1',
        'game': 'qcm',
        'seconds_per_question': 20,
        'questions': <Object?>[
          <String, Object?>{
            'id': 'q-1',
            'prompt': text('Where is Oklo?', 'Où se trouve Oklo ?'),
            'choices': <Object?>[
              <String, Object?>{'id': 'a', 'label': text('Gabon', 'Gabon')},
              <String, Object?>{'id': 'b', 'label': text('Mali', 'Mali')},
            ],
          },
        ],
      }),
    );

    final GameRound round = await repository.start('qcm');

    expect(round.sessionId, 's-1');
    expect(round.kind, GameKind.qcm);
    expect(round.timePerQuestion, const Duration(seconds: 20));
    expect(
      round.questions.single.prompt.of(AppLanguage.fr),
      'Où se trouve Oklo ?',
    );
    expect(round.questions.single.choices.map((GameChoice c) => c.id), <String>[
      'a',
      'b',
    ]);
  });

  test('answer transmet un temps écoulé (choix null)', () async {
    when(() => remote.answer('s-1', 'q-1', null)).thenAnswer(
      (_) async => JsonReader(<String, Object?>{
        'correct': false,
        'timed_out': true,
        'correct_choice_id': 'a',
        'explanation': text('Oklo is in Gabon.', 'Oklo est au Gabon.'),
        'points': 0,
        'score': 120,
        'streak': 0,
        'answered': 12,
        'total': 12,
      }),
    );

    final AnswerOutcome outcome = await repository.answer(
      sessionId: 's-1',
      questionId: 'q-1',
      choiceId: null,
    );

    expect(outcome.timedOut, isTrue);
    expect(outcome.correctChoiceId, 'a');
    expect(outcome.isLast, isTrue);
  });

  test('leaderboard : le joueur hors du top est renvoyé à part', () async {
    when(() => remote.leaderboard()).thenAnswer(
      (_) async => JsonReader(<String, Object?>{
        'entries': <Object?>[
          <String, Object?>{
            'rank': 1,
            'name': 'Awa M.',
            'score': 900,
            'is_me': false,
          },
        ],
        'me': <String, Object?>{
          'rank': 14,
          'name': 'Léa N.',
          'score': 300,
          'is_me': true,
        },
        'players': 24,
      }),
    );

    final Leaderboard board = await repository.fetchLeaderboard();

    expect(board.entries.single.name, 'Awa M.');
    expect(board.me?.rank, 14);
    expect(board.players, 24);
  });

  test('un 403 GAMES_NOT_OPEN devient une erreur typée', () async {
    final RequestOptions options = RequestOptions(path: '/games');
    when(() => remote.games()).thenThrow(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<Object?>(
          requestOptions: options,
          statusCode: 403,
          data: <String, Object?>{
            'error': <String, Object?>{
              'code': 'GAMES_NOT_OPEN',
              'message': 'The games are not open yet.',
            },
          },
        ),
      ),
    );

    await expectLater(
      repository.fetchGames(),
      throwsA(isA<GamesNotOpenFailure>()),
    );
  });

  test('un JSON inattendu ne fait pas planter l\'appli', () async {
    when(() => remote.stats()).thenAnswer(
      (_) async => JsonReader(<String, Object?>{'total_score': 'beaucoup'}),
    );

    await expectLater(repository.fetchStats(), throwsA(isA<AppFailure>()));
  });
}
