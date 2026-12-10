import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/games_repository_impl.dart';
import '../../domain/game_models.dart';
import '../../domain/games_repository.dart';

part 'game_play_controller.g.dart';

/// États d'une partie. `sealed` : l'écran doit traiter chaque cas, le
/// compilateur le vérifie (comme les `AppFailure`).
sealed class GamePlayState {
  const GamePlayState();
}

final class GameLoading extends GamePlayState {
  const GameLoading();
}

final class GameFailed extends GamePlayState {
  const GameFailed(this.failure);
  final AppFailure failure;
}

/// Une question est à l'écran (avant ou après la réponse).
final class GamePlaying extends GamePlayState {
  const GamePlaying({
    required this.round,
    required this.index,
    required this.score,
    required this.streak,
    this.selectedChoiceId,
    this.outcome,
    this.submitting = false,
    this.answerError,
  });

  final GameRound round;
  final int index;
  final int score;
  final int streak;

  /// Choix du joueur (affiché tout de suite, avant le verdict du serveur).
  final String? selectedChoiceId;

  /// Verdict du serveur : bonne réponse et explication révélées.
  final AnswerOutcome? outcome;
  final bool submitting;

  /// Échec d'envoi de la réponse (réseau) : on propose de réessayer.
  final AppFailure? answerError;

  GameQuestion get question => round.questions[index];
  bool get revealed => outcome != null;
  int get total => round.questions.length;

  GamePlaying copyWith({
    int? index,
    int? score,
    int? streak,
    String? selectedChoiceId,
    AnswerOutcome? outcome,
    bool? submitting,
    AppFailure? answerError,
    bool resetAnswer = false,
  }) {
    return GamePlaying(
      round: round,
      index: index ?? this.index,
      score: score ?? this.score,
      streak: streak ?? this.streak,
      selectedChoiceId: resetAnswer
          ? null
          : (selectedChoiceId ?? this.selectedChoiceId),
      outcome: resetAnswer ? null : (outcome ?? this.outcome),
      submitting: submitting ?? this.submitting,
      answerError: answerError,
    );
  }
}

/// Dernière réponse donnée : bilan en cours de calcul par le serveur.
final class GameFinishing extends GamePlayState {
  const GameFinishing(this.score);
  final int score;
}

final class GameOver extends GamePlayState {
  const GameOver({required this.round, required this.result});
  final GameRound round;
  final GameResult result;
}

/// Déroulé d'une partie de [gameCode].
///
/// Le chrono affiché est piloté par l'écran ; le serveur mesure le temps de
/// son côté (`markReady` → réponse) et calcule seul le score.
///
/// Note pédagogique : un provider « family » (`build(String gameCode)`) =
/// une instance par jeu, libérée en quittant l'écran (auto-dispose). En
/// GetX, ce serait un `Get.put(GameController(code), tag: code)` qu'il
/// faudrait penser à supprimer soi-même.
@riverpod
class GamePlayController extends _$GamePlayController {
  GamesRepository get _repository => ref.read(gamesRepositoryProvider);

  @override
  GamePlayState build(String gameCode) {
    // Lancement juste après la construction (on ne modifie pas l'état
    // pendant build).
    unawaited(Future<void>.microtask(_start));
    return const GameLoading();
  }

  Future<void> _start() async {
    try {
      final GameRound round = await _repository.start(gameCode);
      if (!ref.mounted) return;
      if (round.questions.isEmpty) {
        state = const GameFailed(NotFoundFailure());
        return;
      }
      state = GamePlaying(round: round, index: 0, score: 0, streak: 0);
      _markReady(round.sessionId);
    } on AppFailure catch (failure) {
      if (ref.mounted) state = GameFailed(failure);
    }
  }

  /// Rejouer (nouvelle partie, nouvelles questions tirées au sort).
  Future<void> restart() async {
    state = const GameLoading();
    await _start();
  }

  /// Réponse du joueur ; `null` = temps écoulé. Ignorée si une réponse est
  /// déjà partie pour cette question (double clic, chrono + clic).
  Future<void> answer(String? choiceId) async {
    final GamePlayState current = state;
    if (current is! GamePlaying || current.revealed || current.submitting) {
      return;
    }
    state = current.copyWith(selectedChoiceId: choiceId, submitting: true);
    try {
      final AnswerOutcome outcome = await _repository.answer(
        sessionId: current.round.sessionId,
        questionId: current.question.id,
        choiceId: choiceId,
      );
      if (!ref.mounted) return;
      final GamePlayState latest = state;
      if (latest is! GamePlaying) return;
      state = latest.copyWith(
        outcome: outcome,
        score: outcome.score,
        streak: outcome.streak,
        submitting: false,
      );
    } on ConflictFailure {
      // Déjà répondue (onglet dupliqué…) : on passe à la suite proprement.
      if (ref.mounted) await next(force: true);
    } on AppFailure catch (failure) {
      if (!ref.mounted) return;
      final GamePlayState latest = state;
      if (latest is GamePlaying) {
        state = latest.copyWith(
          submitting: false,
          answerError: failure,
          resetAnswer: true,
        );
      }
    }
  }

  /// Question suivante, ou bilan après la dernière.
  Future<void> next({bool force = false}) async {
    final GamePlayState current = state;
    if (current is! GamePlaying || (!current.revealed && !force)) return;
    if (current.index + 1 >= current.total) {
      await _finish(current);
      return;
    }
    state = current.copyWith(
      index: current.index + 1,
      submitting: false,
      resetAnswer: true,
    );
    _markReady(current.round.sessionId);
  }

  /// Abandon : la partie est close avec les réponses déjà données.
  Future<void> quit() async {
    final GamePlayState current = state;
    if (current is GamePlaying) await _finish(current);
  }

  Future<void> _finish(GamePlaying current) async {
    state = GameFinishing(current.score);
    try {
      final GameResult result = await _repository.finish(
        current.round.sessionId,
      );
      if (ref.mounted) state = GameOver(round: current.round, result: result);
    } on AppFailure catch (failure) {
      if (ref.mounted) state = GameFailed(failure);
    }
  }

  void _markReady(String sessionId) {
    // Sans réseau, le serveur garde l'heure de la réponse précédente : le
    // joueur n'est pas pénalisé au-delà du chrono affiché.
    unawaited(_repository.markReady(sessionId).catchError((Object _) {}));
  }
}

/// Catalogue des jeux avec les records du joueur.
@riverpod
Future<List<GameInfo>> gamesCatalog(Ref ref) =>
    ref.watch(gamesRepositoryProvider).fetchGames();
