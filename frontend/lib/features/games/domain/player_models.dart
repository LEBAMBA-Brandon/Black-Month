import '../../../core/l10n/localized_text.dart';

/// Statistiques d'un jeu pour la page profil.
final class GameStats {
  const GameStats({
    required this.code,
    required this.title,
    required this.bestScore,
    required this.averageScore,
    required this.plays,
    required this.playTime,
    required this.correct,
    required this.answered,
    required this.bestStreak,
  });

  final String code;
  final LocalizedText title;
  final int bestScore;
  final int averageScore;
  final int plays;
  final Duration playTime;
  final int correct;
  final int answered;
  final int bestStreak;

  int get accuracy => answered == 0 ? 0 : (100 * correct / answered).round();
}

final class RecentGame {
  const RecentGame({
    required this.gameCode,
    required this.score,
    required this.correct,
    required this.total,
    required this.duration,
    required this.finishedAt,
  });

  final String gameCode;
  final int score;
  final int correct;
  final int total;
  final Duration duration;
  final DateTime? finishedAt;
}

/// Tout ce que la page profil affiche.
final class PlayerStats {
  const PlayerStats({
    required this.totalScore,
    required this.rank,
    required this.players,
    required this.gamesPlayed,
    required this.playTime,
    required this.correct,
    required this.answered,
    required this.accuracy,
    required this.bestStreak,
    required this.games,
    required this.recent,
    required this.ticketNumber,
    required this.memberSince,
  });

  final int totalScore;
  final int? rank;
  final int players;
  final int gamesPlayed;
  final Duration playTime;
  final int correct;
  final int answered;
  final int accuracy;
  final int bestStreak;
  final List<GameStats> games;
  final List<RecentGame> recent;
  final String? ticketNumber;
  final DateTime? memberSince;
}

final class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.score,
    required this.isMe,
  });

  final int rank;
  final String name;
  final int score;
  final bool isMe;
}

final class Leaderboard {
  const Leaderboard({
    required this.entries,
    required this.me,
    required this.players,
  });

  final List<LeaderboardEntry> entries;
  final LeaderboardEntry? me;
  final int players;
}
