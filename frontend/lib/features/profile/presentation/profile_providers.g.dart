// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Statistiques du joueur (page profil). Relu à chaque ouverture de la page.

@ProviderFor(playerStats)
final playerStatsProvider = PlayerStatsProvider._();

/// Statistiques du joueur (page profil). Relu à chaque ouverture de la page.

final class PlayerStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlayerStats>,
          PlayerStats,
          FutureOr<PlayerStats>
        >
    with $FutureModifier<PlayerStats>, $FutureProvider<PlayerStats> {
  /// Statistiques du joueur (page profil). Relu à chaque ouverture de la page.
  PlayerStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerStatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerStatsHash();

  @$internal
  @override
  $FutureProviderElement<PlayerStats> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PlayerStats> create(Ref ref) {
    return playerStats(ref);
  }
}

String _$playerStatsHash() => r'b54da8bdf0b99251598829403775d0d4180a4d84';

/// Classement général (top 20 + ma place).

@ProviderFor(leaderboard)
final leaderboardProvider = LeaderboardProvider._();

/// Classement général (top 20 + ma place).

final class LeaderboardProvider
    extends
        $FunctionalProvider<
          AsyncValue<Leaderboard>,
          Leaderboard,
          FutureOr<Leaderboard>
        >
    with $FutureModifier<Leaderboard>, $FutureProvider<Leaderboard> {
  /// Classement général (top 20 + ma place).
  LeaderboardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'leaderboardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$leaderboardHash();

  @$internal
  @override
  $FutureProviderElement<Leaderboard> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Leaderboard> create(Ref ref) {
    return leaderboard(ref);
  }
}

String _$leaderboardHash() => r'891450d2d5485a87cf2fa187e912d7bf66dbe3c9';
