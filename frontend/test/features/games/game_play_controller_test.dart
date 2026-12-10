import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/core/l10n/localized_text.dart';
import 'package:black_month/features/games/data/games_repository_impl.dart';
import 'package:black_month/features/games/domain/game_models.dart';
import 'package:black_month/features/games/domain/games_repository.dart';
import 'package:black_month/features/games/presentation/play/game_play_controller.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:test/test.dart';

class MockGamesRepository extends Mock implements GamesRepository {}

const LocalizedText _t = LocalizedText(en: 'text', fr: 'texte');

GameQuestion _question(String id) => GameQuestion(
  id: id,
  prompt: _t,
  choices: const <GameChoice>[
    GameChoice(id: 'true', label: _t),
    GameChoice(id: 'false', label: _t),
  ],
);

AnswerOutcome _outcome({
  required bool correct,
  required int score,
  required int answered,
}) => AnswerOutcome(
  correct: correct,
  timedOut: false,
  correctChoiceId: 'true',
  explanation: _t,
  points: correct ? 150 : 0,
  score: score,
  streak: correct ? 1 : 0,
  answered: answered,
  total: 2,
);

void main() {
  late MockGamesRepository repository;
  late ProviderContainer container;

  final GameRound round = GameRound(
    sessionId: 's-1',
    gameCode: 'quiz',
    secondsPerQuestion: 10,
    questions: <GameQuestion>[_question('q-1'), _question('q-2')],
  );

  const GameResult result = GameResult(
    score: 150,
    correct: 1,
    answered: 2,
    total: 2,
    bestStreak: 1,
    duration: Duration(seconds: 9),
    previousBest: 0,
    isNewBest: true,
    rank: 3,
  );

  GamePlayController controller() =>
      container.read(gamePlayControllerProvider('quiz').notifier);
  GamePlayState state() => container.read(gamePlayControllerProvider('quiz'));

  /// Démarre la partie et attend la première question.
  Future<void> startGame() async {
    container.listen(gamePlayControllerProvider('quiz'), (_, _) {});
    await pumpEventQueue();
  }

  setUp(() {
    repository = MockGamesRepository();
    container = ProviderContainer(
      overrides: [gamesRepositoryProvider.overrideWithValue(repository)],
    );
    when(() => repository.start('quiz')).thenAnswer((_) async => round);
    when(() => repository.markReady(any())).thenAnswer((_) async {});
  });

  tearDown(() => container.dispose());

  test('démarre sur la première question et lance le chrono serveur', () async {
    await startGame();

    final GamePlayState s = state();
    expect(s, isA<GamePlaying>());
    expect((s as GamePlaying).index, 0);
    verify(() => repository.markReady('s-1')).called(1);
  });

  test('une partie complète mène au bilan', () async {
    when(
      () => repository.answer(
        sessionId: 's-1',
        questionId: 'q-1',
        choiceId: 'true',
      ),
    ).thenAnswer((_) async => _outcome(correct: true, score: 150, answered: 1));
    when(
      () => repository.answer(
        sessionId: 's-1',
        questionId: 'q-2',
        choiceId: null,
      ),
    ).thenAnswer(
      (_) async => _outcome(correct: false, score: 150, answered: 2),
    );
    when(() => repository.finish('s-1')).thenAnswer((_) async => result);

    await startGame();
    await controller().answer('true');
    expect((state() as GamePlaying).score, 150);
    expect((state() as GamePlaying).revealed, isTrue);

    await controller().next();
    expect((state() as GamePlaying).index, 1);
    expect((state() as GamePlaying).revealed, isFalse);

    await controller().answer(null); // chrono écoulé
    await controller().next();

    final GamePlayState s = state();
    expect(s, isA<GameOver>());
    expect((s as GameOver).result.isNewBest, isTrue);
  });

  test('un double clic n\'envoie qu\'une réponse', () async {
    when(
      () => repository.answer(
        sessionId: 's-1',
        questionId: 'q-1',
        choiceId: any(named: 'choiceId'),
      ),
    ).thenAnswer((_) async => _outcome(correct: true, score: 150, answered: 1));

    await startGame();
    await Future.wait(<Future<void>>[
      controller().answer('true'),
      controller().answer('false'),
    ]);

    verify(
      () => repository.answer(
        sessionId: 's-1',
        questionId: 'q-1',
        choiceId: any(named: 'choiceId'),
      ),
    ).called(1);
  });

  test('coupure réseau : la question reste jouable avec un message', () async {
    when(
      () => repository.answer(
        sessionId: 's-1',
        questionId: 'q-1',
        choiceId: 'true',
      ),
    ).thenThrow(const NetworkFailure());

    await startGame();
    await controller().answer('true');

    final GamePlaying s = state() as GamePlaying;
    expect(s.answerError, isA<NetworkFailure>());
    expect(s.submitting, isFalse);
    expect(s.selectedChoiceId, isNull);
  });

  test('jeux fermés : état d\'échec affichable', () async {
    when(() => repository.start('quiz'))
        .thenThrow(const GamesNotOpenFailure(null));

    await startGame();

    expect(state(), isA<GameFailed>());
  });
}
