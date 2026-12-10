import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion/motion.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/game_models.dart';
import 'games_strings.dart';
import 'play/game_play_controller.dart';
import 'player_shell.dart';

/// Accueil des jeux : les deux défis en grandes cartes animées, avec le
/// meilleur score du joueur.
class GamesHubScreen extends ConsumerWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<GameInfo>> games = ref.watch(gamesCatalogProvider);
    return PlayerShell(
      tab: PlayerTab.games,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(gamesCatalogProvider.future),
        child: switch (games) {
          AsyncData<List<GameInfo>>(:final List<GameInfo> value) => _HubContent(
            games: value,
          ),
          AsyncError<List<GameInfo>>(:final Object error) => AppErrorView(
            error: error,
            onRetry: () => ref.invalidate(gamesCatalogProvider),
          ),
          _ => const AppLoadingView(),
        },
      ),
    );
  }
}

class _HubContent extends ConsumerWidget {
  const _HubContent({required this.games});

  final List<GameInfo> games;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final AuthUser? user = ref.watch(authControllerProvider).value;
    final bool wide = WindowSize.of(context) == WindowSize.expanded;

    final List<Widget> cards = <Widget>[
      for (int i = 0; i < games.length; i++)
        FadeSlideIn(
          delay: Duration(milliseconds: 150 + 120 * i),
          child: _GameCard(game: games[i], index: i),
        ),
    ];

    return ResponsiveCenter(
      maxWidth: 1000,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          FadeSlideIn(
            child: Text(
              user == null ? s.chooseGame : s.hello(user.firstName),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: Text(
              s.chooseGameSubtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < cards.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 20),
                    Expanded(child: cards[i]),
                  ],
                ],
              ),
            )
          else
            for (final Widget card in cards) ...<Widget>[
              card,
              const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }
}

/// Carte d'un jeu : bandeau en dégradé avec une icône qui flotte, titre,
/// règles, record, bouton « Jouer ». Se soulève au survol (souris).
class _GameCard extends StatefulWidget {
  const _GameCard({required this.game, required this.index});

  final GameInfo game;
  final int index;

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final GameInfo game = widget.game;
    final bool quiz = game.kind == GameKind.quiz;
    final List<Color> gradient = quiz
        ? <Color>[brand.green, brand.blue]
        : <Color>[brand.navy, brand.red];

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.02 : 1,
        duration: const Duration(milliseconds: 200),
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: _hover ? 8 : 1,
          color: scheme.surfaceContainerLow,
          child: InkWell(
            onTap: () => context.go(RoutePaths.play(game.code)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradient,
                    ),
                  ),
                  child: Stack(
                    children: <Widget>[
                      Positioned(
                        left: 20,
                        top: 16,
                        child: Chip(
                          label: Text(s.gameKindLabel(game.kind)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      Center(
                        child: _FloatingIcon(
                          icon: quiz
                              ? Icons.bolt_rounded
                              : Icons.psychology_alt_rounded,
                          color: brand.white,
                          phase: widget.index * 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        game.title.of(s.language),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        game.description.of(s.language),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.timer_outlined,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              s.questionsCount(
                                game.questionsPerSession,
                                game.secondsPerQuestion,
                              ),
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _RecordRow(game: game),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.go(RoutePaths.play(game.code)),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(game.plays == 0 ? s.play : s.playAgain),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.game});

  final GameInfo game;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    if (game.plays == 0) {
      return Text(
        s.notPlayedYet,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    return Row(
      children: <Widget>[
        Icon(Icons.emoji_events_rounded, color: theme.colorScheme.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            s.labelValue(s.bestScore, s.number(game.bestScore)),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          s.labelValue(s.playsLabel, '${game.plays}'),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Icône qui flotte doucement de haut en bas.
class _FloatingIcon extends StatefulWidget {
  const _FloatingIcon({
    required this.icon,
    required this.color,
    required this.phase,
  });

  final IconData icon;
  final Color color;
  final double phase;

  @override
  State<_FloatingIcon> createState() => _FloatingIconState();
}

class _FloatingIconState extends State<_FloatingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
    value: widget.phase,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) => Transform.translate(
        offset: Offset(
          0,
          -8 + 16 * Curves.easeInOut.transform(_controller.value),
        ),
        child: child,
      ),
      child: Icon(widget.icon, size: 72, color: widget.color),
    );
  }
}
