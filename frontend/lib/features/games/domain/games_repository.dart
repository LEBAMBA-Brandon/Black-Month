import 'game_models.dart';
import 'player_models.dart';

/// Accès aux jeux. Toutes les méthodes lèvent une `AppFailure` en cas
/// d'erreur (403 `GAMES_NOT_OPEN` hors de l'événement, réseau…).
abstract interface class GamesRepository {
  Future<List<GameInfo>> fetchGames();

  Future<GameRound> start(String gameCode);

  /// La question est affichée : le chrono du serveur démarre.
  Future<void> markReady(String sessionId);

  /// [choiceId] `null` : temps écoulé sans réponse.
  Future<AnswerOutcome> answer({
    required String sessionId,
    required String questionId,
    required String? choiceId,
  });

  Future<GameResult> finish(String sessionId);

  Future<PlayerStats> fetchStats();

  Future<Leaderboard> fetchLeaderboard();
}
