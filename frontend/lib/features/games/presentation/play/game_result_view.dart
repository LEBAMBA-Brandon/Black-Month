import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/motion/confetti.dart';
import '../../../../core/widgets/motion/motion.dart';
import '../../../profile/presentation/profile_providers.dart';
import '../../domain/game_models.dart';
import '../games_strings.dart';
import 'game_play_controller.dart';

/// Bilan de fin de partie : score qui défile, trophée, statistiques et
/// confettis en cas de record.
class GameResultView extends ConsumerStatefulWidget {
  const GameResultView({
    super.key,
    required this.result,
    required this.onPlayAgain,
  });

  final GameResult result;
  final VoidCallback onPlayAgain;

  @override
  ConsumerState<GameResultView> createState() => _GameResultViewState();
}

class _GameResultViewState extends ConsumerState<GameResultView> {
  @override
  void initState() {
    super.initState();
    // Records, profil et classement ont changé : on les relira.
    Future<void>.microtask(() {
      if (!mounted) return;
      ref
        ..invalidate(gamesCatalogProvider)
        ..invalidate(playerStatsProvider)
        ..invalidate(leaderboardProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final GameResult r = widget.result;
    final bool celebrate = r.isNewBest || r.accuracy >= 70;
    final bool wide = WindowSize.of(context) != WindowSize.compact;

    final List<Widget> tiles = <Widget>[
      _StatTile(
        icon: Icons.track_changes_rounded,
        label: s.accuracyLabel,
        value: s.percent(r.accuracy),
        detail: s.correctOf(r.correct, r.total),
        color: brand.green,
      ),
      _StatTile(
        icon: Icons.local_fire_department_rounded,
        label: s.bestStreakLabel,
        value: '${r.bestStreak}',
        color: brand.red,
      ),
      _StatTile(
        icon: Icons.timer_rounded,
        label: s.timeLabel,
        value: s.duration(r.duration),
        color: brand.blue,
      ),
      _StatTile(
        icon: Icons.leaderboard_rounded,
        label: s.rankLabel,
        value: r.rank == null ? '—' : '#${r.rank}',
        color: brand.gold,
      ),
    ];

    return Stack(
      children: <Widget>[
        ResponsiveCenter(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FadeSlideIn(
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (BuildContext context, double v, Widget? child) =>
                        Transform.scale(scale: v, child: child),
                    child: Icon(
                      r.isNewBest
                          ? Icons.emoji_events_rounded
                          : Icons.workspace_premium_rounded,
                      size: 96,
                      color: brand.gold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeSlideIn(
                delay: const Duration(milliseconds: 150),
                child: Text(
                  r.isNewBest
                      ? s.newRecord
                      : (r.accuracy >= 50 ? s.wellPlayed : s.gameOverTitle),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: r.isNewBest ? theme.colorScheme.secondary : null,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              CountUpText(
                value: r.score,
                format: s.number,
                textAlign: TextAlign.center,
                duration: const Duration(milliseconds: 1600),
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                s.scoreLabel.toUpperCase(),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(letterSpacing: 3),
              ),
              if (r.previousBest > 0) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  s.previousBest(s.number(r.previousBest)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: wide ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: wide ? 0.95 : 1.35,
                children: <Widget>[
                  for (int i = 0; i < tiles.length; i++)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 400 + 100 * i),
                      child: tiles[i],
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: widget.onPlayAgain,
                icon: const Icon(Icons.replay_rounded),
                label: Text(s.playAgain),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.go(RoutePaths.leaderboard),
                icon: const Icon(Icons.leaderboard_rounded),
                label: Text(s.seeLeaderboard),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => context.go(RoutePaths.games),
                child: Text(s.backToGames),
              ),
            ],
          ),
        ),
        if (celebrate) const Positioned.fill(child: ConfettiOverlay()),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            FittedBox(
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (detail != null)
              Text(
                detail!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
          ],
        ),
      ),
    );
  }
}
