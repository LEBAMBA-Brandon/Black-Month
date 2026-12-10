import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../games/data/games_repository_impl.dart';
import '../../games/domain/player_models.dart';

part 'profile_providers.g.dart';

/// Statistiques du joueur (page profil). Relu à chaque ouverture de la page.
@riverpod
Future<PlayerStats> playerStats(Ref ref) =>
    ref.watch(gamesRepositoryProvider).fetchStats();

/// Classement général (top 20 + ma place).
@riverpod
Future<Leaderboard> leaderboard(Ref ref) =>
    ref.watch(gamesRepositoryProvider).fetchLeaderboard();
