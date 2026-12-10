import '../../../core/l10n/localized_text.dart';

/// Les deux jeux de la démonstration.
enum GameKind {
  /// Vrai ou faux chronométré.
  quiz,

  /// QCM à 4 choix.
  qcm;

  static GameKind fromCode(String code) =>
      code == 'qcm' ? GameKind.qcm : GameKind.quiz;
}

/// Un jeu du catalogue, avec les records du joueur.
final class GameInfo {
  const GameInfo({
    required this.code,
    required this.title,
    required this.description,
    required this.secondsPerQuestion,
    required this.questionsPerSession,
    required this.bestScore,
    required this.plays,
    required this.bestStreak,
  });

  final String code;
  final LocalizedText title;
  final LocalizedText description;
  final int secondsPerQuestion;
  final int questionsPerSession;
  final int bestScore;
  final int plays;
  final int bestStreak;

  GameKind get kind => GameKind.fromCode(code);
}

final class GameChoice {
  const GameChoice({required this.id, required this.label});

  final String id;
  final LocalizedText label;
}

/// Question telle que reçue : SANS la bonne réponse (révélée après coup).
final class GameQuestion {
  const GameQuestion({
    required this.id,
    required this.prompt,
    required this.choices,
  });

  final String id;
  final LocalizedText prompt;
  final List<GameChoice> choices;
}

/// Une partie lancée.
final class GameRound {
  const GameRound({
    required this.sessionId,
    required this.gameCode,
    required this.secondsPerQuestion,
    required this.questions,
  });

  final String sessionId;
  final String gameCode;
  final int secondsPerQuestion;
  final List<GameQuestion> questions;

  GameKind get kind => GameKind.fromCode(gameCode);
  Duration get timePerQuestion => Duration(seconds: secondsPerQuestion);
}

/// Verdict du serveur pour une réponse.
final class AnswerOutcome {
  const AnswerOutcome({
    required this.correct,
    required this.timedOut,
    required this.correctChoiceId,
    required this.explanation,
    required this.points,
    required this.score,
    required this.streak,
    required this.answered,
    required this.total,
  });

  final bool correct;
  final bool timedOut;
  final String correctChoiceId;
  final LocalizedText explanation;
  final int points;
  final int score;
  final int streak;
  final int answered;
  final int total;

  bool get isLast => answered >= total;
}

/// Bilan de fin de partie.
final class GameResult {
  const GameResult({
    required this.score,
    required this.correct,
    required this.answered,
    required this.total,
    required this.bestStreak,
    required this.duration,
    required this.previousBest,
    required this.isNewBest,
    required this.rank,
  });

  final int score;
  final int correct;
  final int answered;
  final int total;
  final int bestStreak;
  final Duration duration;
  final int previousBest;
  final bool isNewBest;
  final int? rank;

  /// Pourcentage de bonnes réponses (0 à 100).
  int get accuracy => total == 0 ? 0 : (100 * correct / total).round();
}
