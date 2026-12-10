import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/branding/brand_logo.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion/animated_backdrop.dart';
import '../../../core/widgets/motion/motion.dart';
import '../../../core/widgets/settings_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/logout_button.dart';
import '../../games/presentation/games_strings.dart';
import '../domain/event_status.dart';
import 'event_status_controller.dart';

/// Salle d'attente (F-15 à F-17) : compte à rebours calé sur l'horloge du
/// serveur. À zéro, le controller redemande l'état et le router bascule vers
/// l'intro animée puis les jeux.
class WaitingRoomScreen extends ConsumerWidget {
  const WaitingRoomScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EventStatus> status = ref.watch(
      eventStatusControllerProvider,
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        titleSpacing: 16,
        title: const BrandWordmark(logoSize: 34),
        actions: const <Widget>[
          SettingsButtons(),
          LogoutButton(),
          SizedBox(width: 8),
        ],
      ),
      body: AnimatedBackdrop(
        intensity: 1.3,
        child: switch (status) {
          AsyncData<EventStatus>(:final EventStatus value) => _WaitingContent(
            status: value,
          ),
          AsyncError<EventStatus>(:final Object error) => AppErrorView(
            error: error,
            onRetry: () => ref.invalidate(eventStatusControllerProvider),
          ),
          _ => AppLoadingView(label: context.s.fetchingOfficialTime),
        },
      ),
    );
  }
}

class _WaitingContent extends ConsumerWidget {
  const _WaitingContent({required this.status});

  final EventStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final AuthUser? user = ref.watch(authControllerProvider).value;
    final bool closed = status.phase == EventPhase.closed;

    return ResponsiveCenter(
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: kToolbarHeight),
          const FadeSlideIn(child: Center(child: _GlowingLogo())),
          const SizedBox(height: 20),
          if (user != null)
            FadeSlideIn(
              delay: const Duration(milliseconds: 150),
              child: Text(
                s.hello(user.firstName),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: 8),
          FadeSlideIn(
            delay: const Duration(milliseconds: 250),
            child: Text(
              closed ? s.gamesOver : s.gamesOpenIn,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          if (!closed)
            const FadeSlideIn(
              delay: Duration(milliseconds: 350),
              child: _Countdown(),
            ),
          const SizedBox(height: 20),
          _OpeningInfo(status: status),
          const SizedBox(height: 28),
          if (!closed)
            const FadeSlideIn(
              delay: Duration(milliseconds: 500),
              child: _TipsCarousel(),
            ),
        ],
      ),
    );
  }
}

/// Logo qui tourne, entouré d'un halo qui respire.
class _GlowingLogo extends StatelessWidget {
  const _GlowingLogo();

  @override
  Widget build(BuildContext context) {
    final BrandColors brand = context.brand;
    final bool reduce = reduceMotionOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeInOut,
      builder: (BuildContext context, double glow, Widget? child) =>
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: brand.gold.withValues(alpha: 0.35 * glow),
                  blurRadius: 40 * glow,
                  spreadRadius: 4 * glow,
                ),
              ],
            ),
            child: child,
          ),
      child: BrandLogo(size: 104, spin: !reduce),
    );
  }
}

/// Compte à rebours : cartes jours/heures/minutes/secondes dont les chiffres
/// glissent ; dans les 10 dernières secondes, un grand chiffre qui pulse.
class _Countdown extends ConsumerWidget {
  const _Countdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppStrings s = context.s;
    final Duration remaining =
        ref.watch(openingCountdownProvider).value ?? Duration.zero;
    final CountdownParts parts = splitCountdown(remaining);

    if (remaining == Duration.zero) return const _OpeningNow();
    if (remaining.inSeconds <= 10) {
      return _FinalSeconds(seconds: remaining.inSeconds);
    }

    final List<({int value, String label})> units =
        <({int value, String label})>[
          if (parts.days > 0) (value: parts.days, label: s.unitDays),
          (value: parts.hours, label: s.unitHours),
          (value: parts.minutes, label: s.unitMinutes),
          (value: parts.seconds, label: s.unitSeconds),
        ];
    return Semantics(
      label: s.countdownSemantics(
        parts.days,
        parts.hours,
        parts.minutes,
        parts.seconds,
      ),
      excludeSemantics: true,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < units.length; i++) ...<Widget>[
            if (i > 0) const _Separator(),
            Expanded(
              child: _CountdownCard(
                value: units[i].value,
                label: units[i].label,
                accent: i == units.length - 1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        ':',
        style: theme.textTheme.headlineLarge?.copyWith(
          color: theme.colorScheme.secondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const _CountdownCard({
    required this.value,
    required this.label,
    required this.accent,
  });

  final int value;
  final String label;

  /// La carte des secondes est mise en avant (couleur or).
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool large = WindowSize.of(context) != WindowSize.compact;
    final Color background = accent
        ? scheme.secondaryContainer
        : scheme.primaryContainer;
    final Color foreground = accent
        ? scheme.onSecondaryContainer
        : scheme.onPrimaryContainer;
    final TextStyle? numberStyle =
        (large ? theme.textTheme.displayMedium : theme.textTheme.headlineLarge)
            ?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            );
    return Card(
      color: background,
      elevation: 2,
      shadowColor: scheme.shadow.withValues(alpha: 0.3),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: large ? 22 : 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ClipRect(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  // Le nouveau chiffre tombe d'en haut, l'ancien sort
                  // par le bas.
                  final bool incoming = child.key == ValueKey<int>(value);
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, incoming ? -0.6 : 0.6),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Text(
                  value.toString().padLeft(2, '0'),
                  key: ValueKey<int>(value),
                  style: numberStyle,
                ),
              ),
            ),
            Text(
              label.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 10… 9… 8… : un grand chiffre qui grossit puis se pose à chaque seconde,
/// sur un anneau qui se vide.
class _FinalSeconds extends StatelessWidget {
  const _FinalSeconds({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BrandColors brand = context.brand;
    final Color color = seconds <= 3 ? brand.red : brand.gold;
    return Semantics(
      liveRegion: true,
      label: '$seconds',
      child: SizedBox(
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            SizedBox.square(
              dimension: 200,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: seconds / 10),
                duration: const Duration(milliseconds: 900),
                builder: (BuildContext context, double v, Widget? child) =>
                    CircularProgressIndicator(
                      value: v,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      color: color,
                      backgroundColor: theme.colorScheme.surfaceContainerHigh,
                    ),
              ),
            ),
            TweenAnimationBuilder<double>(
              key: ValueKey<int>(seconds),
              tween: Tween<double>(begin: 1.8, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutBack,
              builder: (BuildContext context, double scale, Widget? child) =>
                  Opacity(
                    opacity: (2 - scale).clamp(0, 1),
                    child: Transform.scale(scale: scale, child: child),
                  ),
              child: Text(
                '$seconds',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpeningNow extends StatelessWidget {
  const _OpeningNow();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        const BrandLogo(size: 72, spin: true),
        const SizedBox(height: 16),
        Text(
          context.s.openingNow,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

/// Date d'ouverture en heure de Libreville, et avertissement si l'état vient
/// du cache (pas de réseau).
class _OpeningInfo extends StatelessWidget {
  const _OpeningInfo({required this.status});

  final EventStatus status;

  /// Libreville = UTC+1, sans heure d'été (section 7).
  static const Duration _librevilleOffset = Duration(hours: 1);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final DateTime opening = status.opensAt.toUtc().add(_librevilleOffset);
    final String when = DateFormat.yMMMMEEEEd(s.localeName)
        .add_Hm()
        .format(opening);
    final String updated = DateFormat.Hm(s.localeName).format(status.fetchedAt);
    return Column(
      children: <Widget>[
        Text(
          s.openingAt(when),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (status.isStale) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            s.staleStatus(updated),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Faits et conseils qui défilent toutes les 7 secondes.
class _TipsCarousel extends StatefulWidget {
  const _TipsCarousel();

  @override
  State<_TipsCarousel> createState() => _TipsCarouselState();
}

class _TipsCarouselState extends State<_TipsCarousel> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (mounted) setState(() => _index++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final List<String> tips = s.waitingTips;
    final String tip = tips[_index % tips.length];
    return Card(
      color: theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.85),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.lightbulb_rounded, color: theme.colorScheme.secondary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    s.waitingTipsTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    layoutBuilder: (Widget? current, List<Widget> previous) =>
                        Stack(
                          alignment: Alignment.topLeft,
                          children: <Widget>[...previous, ?current],
                        ),
                    child: Text(
                      tip,
                      key: ValueKey<String>(tip),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
