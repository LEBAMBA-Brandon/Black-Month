import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/preferences/preferences_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion/motion.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../games/domain/player_models.dart';
import '../../games/presentation/games_strings.dart';
import '../../games/presentation/player_shell.dart';
import 'profile_providers.dart';

/// Page profil : identité, meilleurs scores, temps de jeu, précision,
/// dernières parties et préférences (langue, thème).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<PlayerStats> stats = ref.watch(playerStatsProvider);
    final AuthUser? user = ref.watch(authControllerProvider).value;
    return PlayerShell(
      tab: PlayerTab.profile,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(playerStatsProvider.future),
        child: ResponsiveCenter(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (user != null)
                FadeSlideIn(
                  child: _IdentityCard(user: user, stats: stats.value),
                ),
              const SizedBox(height: 20),
              switch (stats) {
                AsyncData<PlayerStats>(:final PlayerStats value) =>
                  _StatsContent(stats: value),
                AsyncError<PlayerStats>(:final Object error) => AppErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(playerStatsProvider),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(32),
                  child: AppLoadingView(),
                ),
              },
              const SizedBox(height: 24),
              const _PreferencesCard(),
            ],
          ),
        ),
      ),
    );
  }
}

/// En-tête en dégradé marine → vert : initiales, nom, email masqué, billet.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.user, required this.stats});

  final AuthUser user;
  final PlayerStats? stats;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final String initials =
        '${user.firstName.isEmpty ? '' : user.firstName[0]}'
                '${user.lastName.isEmpty ? '' : user.lastName[0]}'
            .toUpperCase();
    final String? ticket = stats?.ticketNumber;
    final DateTime? since = stats?.memberSince;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[brand.navy, brand.green],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 36,
                backgroundColor: brand.gold,
                child: Text(
                  initials,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: brand.navy,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${user.firstName} ${user.lastName}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: brand.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      user.emailMasked,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: brand.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        if (ticket != null)
                          Chip(
                            avatar: const Icon(
                              Icons.confirmation_number_rounded,
                            ),
                            label: Text(s.labelValue(s.ticketLabel, ticket)),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (since != null)
                          Chip(
                            avatar: const Icon(Icons.event_available_rounded),
                            label: Text(s.memberSince(s.shortDate(since))),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats});

  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final WindowSize size = WindowSize.of(context);
    final int? rank = stats.rank;

    final List<Widget> highlights = <Widget>[
      _Highlight(
        icon: Icons.star_rounded,
        color: brand.gold,
        label: s.totalScore,
        detail: rank == null ? null : s.rankOf(rank, stats.players),
        child: CountUpText(
          value: stats.totalScore,
          format: s.number,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      _Highlight(
        icon: Icons.timer_rounded,
        color: brand.blue,
        label: s.playTimeLabel,
        child: Text(
          s.duration(stats.playTime),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      _Highlight(
        icon: Icons.sports_esports_rounded,
        color: brand.green,
        label: s.gamesPlayedLabel,
        child: CountUpText(
          value: stats.gamesPlayed,
          format: s.number,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      _Highlight(
        icon: Icons.local_fire_department_rounded,
        color: brand.red,
        label: s.bestStreakLabel,
        child: CountUpText(
          value: stats.bestStreak,
          format: s.number,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            FadeSlideIn(child: _AccuracyRing(percent: stats.accuracy)),
            const SizedBox(width: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: size == WindowSize.compact ? 2 : 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: size == WindowSize.compact ? 1.25 : 1.1,
                children: <Widget>[
                  for (int i = 0; i < highlights.length; i++)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 100 * i),
                      child: highlights[i],
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(s.perGameTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        for (int i = 0; i < stats.games.length; i++)
          FadeSlideIn(
            delay: Duration(milliseconds: 300 + 100 * i),
            child: _GameStatsCard(game: stats.games[i]),
          ),
        const SizedBox(height: 16),
        Text(s.recentGamesTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        if (stats.recent.isEmpty)
          Text(
            s.noGamesYet,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          Card(
            color: theme.colorScheme.surfaceContainerLow,
            child: Column(
              children: <Widget>[
                for (final RecentGame game in stats.recent)
                  _RecentGameTile(game: game, stats: stats),
              ],
            ),
          ),
      ],
    );
  }
}

/// Anneau de précision qui se remplit.
class _AccuracyRing extends StatelessWidget {
  const _AccuracyRing({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    return SizedBox.square(
      dimension: 128,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: percent / 100),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double v, Widget? child) => Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CircularProgressIndicator(
              value: v,
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    s.percent((v * 100).round()),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(s.accuracyLabel, style: theme.textTheme.labelSmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.icon,
    required this.color,
    required this.label,
    required this.child,
    this.detail,
  });

  final IconData icon;
  final Color color;
  final String label;
  final Widget child;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: color),
            const SizedBox(height: 4),
            FittedBox(child: child),
            Text(
              label,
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
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GameStatsCard extends StatelessWidget {
  const _GameStatsCard({required this.game});

  final GameStats game;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    game.title.of(s.language),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(
                  Icons.emoji_events_rounded,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  s.number(game.bestScore),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: game.accuracy / 100),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double v, Widget? child) =>
                  LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: <Widget>[
                Text(s.labelValue(s.accuracyLabel, s.percent(game.accuracy))),
                Text(s.labelValue(s.averageScore, s.number(game.averageScore))),
                Text(s.labelValue(s.playsLabel, '${game.plays}')),
                Text(s.labelValue(s.playTimeLabel, s.duration(game.playTime))),
                Text(s.labelValue(s.bestStreakLabel, '${game.bestStreak}')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentGameTile extends StatelessWidget {
  const _RecentGameTile({required this.game, required this.stats});

  final RecentGame game;
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final String title =
        stats.games
            .where((GameStats g) => g.code == game.gameCode)
            .map((GameStats g) => g.title.of(s.language))
            .firstOrNull ??
        game.gameCode;
    final DateTime? at = game.finishedAt;
    return ListTile(
      leading: Icon(
        game.gameCode == 'qcm'
            ? Icons.psychology_alt_rounded
            : Icons.bolt_rounded,
        color: theme.colorScheme.tertiary,
      ),
      title: Text(title),
      subtitle: Text(
        <String>[
          s.correctOf(game.correct, game.total),
          s.duration(game.duration),
          if (at != null) s.dateTime(at),
        ].join(' · '),
      ),
      trailing: Text(
        s.number(game.score),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// Langue et thème, aussi accessibles depuis l'en-tête.
class _PreferencesCard extends ConsumerWidget {
  const _PreferencesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final AppPreferences prefs = ref.watch(preferencesControllerProvider);
    final PreferencesController controller = ref.read(
      preferencesControllerProvider.notifier,
    );
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(s.preferencesTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(s.languageLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<AppLanguage>(
              segments: <ButtonSegment<AppLanguage>>[
                for (final AppLanguage l in AppLanguage.values)
                  ButtonSegment<AppLanguage>(
                    value: l,
                    label: Text(l.nativeName),
                    icon: const Icon(Icons.translate_rounded),
                  ),
              ],
              selected: <AppLanguage>{prefs.language},
              onSelectionChanged: (Set<AppLanguage> v) =>
                  controller.setLanguage(v.first),
            ),
            const SizedBox(height: 16),
            Text(s.theme, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<AppThemeMode>(
              segments: <ButtonSegment<AppThemeMode>>[
                ButtonSegment<AppThemeMode>(
                  value: AppThemeMode.system,
                  label: Text(s.themeSystem),
                  icon: const Icon(Icons.brightness_auto_rounded),
                ),
                ButtonSegment<AppThemeMode>(
                  value: AppThemeMode.light,
                  label: Text(s.themeLight),
                  icon: const Icon(Icons.light_mode_rounded),
                ),
                ButtonSegment<AppThemeMode>(
                  value: AppThemeMode.dark,
                  label: Text(s.themeDark),
                  icon: const Icon(Icons.dark_mode_rounded),
                ),
              ],
              selected: <AppThemeMode>{prefs.themeMode},
              onSelectionChanged: (Set<AppThemeMode> v) =>
                  controller.setThemeMode(v.first),
            ),
          ],
        ),
      ),
    );
  }
}
