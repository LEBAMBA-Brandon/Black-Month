import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion/motion.dart';
import '../../../core/widgets/state_views.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/player_models.dart';
import 'games_strings.dart';
import 'player_shell.dart';

/// Classement général : podium animé pour le top 3, puis la liste.
/// Seuls les prénoms et l'initiale du nom sont affichés (section 10).
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Leaderboard> board = ref.watch(leaderboardProvider);
    return PlayerShell(
      tab: PlayerTab.leaderboard,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(leaderboardProvider.future),
        child: switch (board) {
          AsyncData<Leaderboard>(:final Leaderboard value) => _BoardContent(
            board: value,
          ),
          AsyncError<Leaderboard>(:final Object error) => AppErrorView(
            error: error,
            onRetry: () => ref.invalidate(leaderboardProvider),
          ),
          _ => const AppLoadingView(),
        },
      ),
    );
  }
}

class _BoardContent extends StatelessWidget {
  const _BoardContent({required this.board});

  final Leaderboard board;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final List<LeaderboardEntry> top = board.entries.take(3).toList();
    final List<LeaderboardEntry> rest = board.entries.skip(3).toList();
    final LeaderboardEntry? me = board.me;
    final bool meInList = board.entries.any((LeaderboardEntry e) => e.isMe);

    return ResponsiveCenter(
      maxWidth: 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            s.leaderboardTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            s.playersCount(board.players),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (board.entries.isEmpty)
            _EmptyBoard(message: s.leaderboardEmpty)
          else ...<Widget>[
            _Podium(entries: top),
            const SizedBox(height: 16),
            for (int i = 0; i < rest.length; i++)
              FadeSlideIn(
                delay: Duration(milliseconds: 600 + 50 * i),
                child: _EntryTile(entry: rest[i]),
              ),
          ],
          const SizedBox(height: 16),
          if (me != null && !meInList) ...<Widget>[
            Text(s.yourRank, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            _EntryTile(entry: me),
          ] else if (me == null && board.entries.isNotEmpty)
            Text(
              s.notRankedYet,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.emoji_events_outlined,
            size: 72,
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

/// 2e — 1er — 3e : les marches montent l'une après l'autre.
class _Podium extends StatelessWidget {
  const _Podium({required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final BrandColors brand = context.brand;
    final bool large = WindowSize.of(context) != WindowSize.compact;
    final double unit = large ? 1.2 : 1;
    // Ordre visuel : 2e, 1er, 3e.
    final List<(int, double, Color, int)> slots = <(int, double, Color, int)>[
      (1, 110 * unit, brand.blue, 1),
      (0, 150 * unit, brand.gold, 0),
      (2, 85 * unit, brand.red, 2),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (final (int index, double height, Color color, int order) in slots)
          Expanded(
            child: index < entries.length
                ? _PodiumStep(
                    entry: entries[index],
                    height: height,
                    color: color,
                    delay: Duration(milliseconds: 150 + 180 * (2 - order)),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

class _PodiumStep extends StatelessWidget {
  const _PodiumStep({
    required this.entry,
    required this.height,
    required this.color,
    required this.delay,
  });

  final LeaderboardEntry entry;
  final double height;
  final Color color;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    return FadeSlideIn(
      delay: delay,
      offset: const Offset(0, 0.4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (entry.rank == 1)
              Icon(
                Icons.workspace_premium_rounded,
                color: brand.gold,
                size: 32,
              ),
            CircleAvatar(
              radius: 26,
              backgroundColor: color,
              child: Text(
                entry.name.isEmpty ? '?' : entry.name[0].toUpperCase(),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: brand.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              entry.isMe ? '${entry.name} (${s.you})' : entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: entry.isMe ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            Text(
              '${s.number(entry.score)} ${s.pointsShort}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: height),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutBack,
              builder: (BuildContext context, double h, Widget? child) =>
                  Container(
                    height: h.clamp(0, double.infinity),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.85),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                    ),
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 10),
                    child: child,
                  ),
              child: Text(
                '${entry.rank}',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: brand.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppStrings s = context.s;
    return Card(
      color: entry.isMe ? scheme.primaryContainer : scheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: SizedBox(
          width: 36,
          child: Text(
            '#${entry.rank}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: entry.isMe ? scheme.onPrimaryContainer : scheme.primary,
            ),
          ),
        ),
        title: Text(
          entry.isMe ? '${entry.name} (${s.you})' : entry.name,
          style: TextStyle(
            fontWeight: entry.isMe ? FontWeight.w800 : FontWeight.w500,
            color: entry.isMe ? scheme.onPrimaryContainer : null,
          ),
        ),
        trailing: Text(
          '${s.number(entry.score)} ${s.pointsShort}',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: entry.isMe ? scheme.onPrimaryContainer : null,
          ),
        ),
      ),
    );
  }
}
