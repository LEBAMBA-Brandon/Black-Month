import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/branding/brand_logo.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion/motion.dart';
import '../../../core/widgets/settings_buttons.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/presentation/logout_button.dart';
import '../../waiting_room/domain/event_status.dart';
import '../domain/admin_models.dart';
import 'admin_controller.dart';
import 'admin_strings.dart';
import 'participants_section.dart';

/// Back-office : pilotage de l'événement (dont la démo « dans 10 min »),
/// indicateurs, graphique des inscriptions, statistiques des jeux et liste
/// des participants.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppStrings s = context.s;
    final AsyncValue<AdminDashboard> dashboard = ref.watch(
      adminDashboardControllerProvider,
    );
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: <Widget>[
            const BrandLogo(size: 32),
            const SizedBox(width: 10),
            Flexible(
              child: Text(s.adminTitle, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: s.refresh,
            onPressed: () => ref
                .read(adminDashboardControllerProvider.notifier)
                .refreshSilently(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SettingsButtons(),
          const LogoutButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: switch (dashboard) {
        AsyncData<AdminDashboard>(:final AdminDashboard value) =>
          _DashboardContent(data: value),
        AsyncError<AdminDashboard>(:final Object error) => AppErrorView(
          error: error,
          onRetry: () => ref.invalidate(adminDashboardControllerProvider),
        ),
        _ => const AppLoadingView(),
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.data});

  final AdminDashboard data;

  @override
  Widget build(BuildContext context) {
    final WindowSize size = WindowSize.of(context);
    final bool wide = size == WindowSize.expanded;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: size.horizontalPadding,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: FadeSlideIn(child: _EventCard(event: data.event)),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 6,
                      child: FadeSlideIn(
                        delay: const Duration(milliseconds: 100),
                        child: _KpiGrid(data: data, columns: 4),
                      ),
                    ),
                  ],
                )
              else ...<Widget>[
                FadeSlideIn(child: _EventCard(event: data.event)),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: _KpiGrid(
                    data: data,
                    columns: size == WindowSize.compact ? 2 : 4,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _RegistrationsChart(days: data.registrations),
                    ),
                    const SizedBox(width: 20),
                    Expanded(child: _GamesCard(data: data)),
                  ],
                )
              else ...<Widget>[
                _RegistrationsChart(days: data.registrations),
                const SizedBox(height: 16),
                _GamesCard(data: data),
              ],
              const SizedBox(height: 20),
              const ParticipantsSection(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pilotage : état en direct, compte à rebours, démo, ouverture forcée.
class _EventCard extends ConsumerStatefulWidget {
  const _EventCard({required this.event});

  final AdminEvent event;

  @override
  ConsumerState<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends ConsumerState<_EventCard> {
  Timer? _ticker;
  bool _busy = false;

  /// Décalage entre l'horloge du serveur et celle de l'appareil.
  late Duration _offset = _computeOffset();

  Duration _computeOffset() =>
      widget.event.serverTime.difference(DateTime.now().toUtc());

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(_EventCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _offset = _computeOffset();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _act(
    Future<AppFailure?> Function(AdminDashboardController c) action, {
    String? confirm,
    String? success,
  }) async {
    final AppStrings s = context.s;
    if (confirm != null) {
      final bool ok =
          await showDialog<bool>(
            context: context,
            builder: (BuildContext context) => AlertDialog(
              content: Text(confirm),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(s.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(s.confirm),
                ),
              ],
            ),
          ) ??
          false;
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    final AppFailure? failure = await action(
      ref.read(adminDashboardControllerProvider.notifier),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null ? (success ?? s.done) : s.failure(failure),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final AdminEvent e = widget.event;
    final DateTime now = DateTime.now().toUtc().add(_offset);

    final (Color color, IconData icon) = switch (e.phase) {
      EventPhase.waiting => (brand.gold, Icons.hourglass_top_rounded),
      EventPhase.open => (brand.green, Icons.play_circle_rounded),
      EventPhase.closed => (brand.red, Icons.stop_circle_rounded),
    };
    final String? countdown = switch (e.phase) {
      EventPhase.waiting when e.opensAt.isAfter(now) => s.opensIn(
        s.duration(e.opensAt.difference(now)),
      ),
      EventPhase.open when e.closesAt.isAfter(now) => s.closesIn(
        s.duration(e.closesAt.difference(now)),
      ),
      _ => null,
    };

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(s.eventControl, style: theme.textTheme.titleLarge),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                _PulsingDot(color: color, active: e.phase != EventPhase.closed),
                const SizedBox(width: 10),
                Icon(icon, color: color),
                const SizedBox(width: 6),
                Text(
                  s.phaseLabel(e.phase),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      e.manualPhase == null ? s.scheduleMode : s.manualOverride,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            if (countdown != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                countdown,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              s.opensAtLabel(s.dateTime(e.opensAt)),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              s.closesAtLabel(s.dateTime(e.closesAt)),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                end: e.capacity == 0 ? 0 : e.seatsTaken / e.capacity,
              ),
              duration: const Duration(milliseconds: 900),
              builder: (BuildContext context, double v, Widget? child) =>
                  LinearProgressIndicator(
                    value: v,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              s.seatsTaken(e.seatsTaken, e.capacity),
              style: theme.textTheme.labelMedium,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.registrationSwitch),
              value: e.registrationOpen,
              onChanged: _busy
                  ? null
                  : (bool v) => _act(
                      (AdminDashboardController c) =>
                          c.setRegistrationOpen(open: v),
                    ),
            ),
            const Divider(height: 24),
            // La démo : l'action phare de la présentation.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[brand.navy, brand.green],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(Icons.rocket_launch_rounded, color: brand.gold),
                        const SizedBox(width: 8),
                        Text(
                          s.demoTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: brand.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.demoHelp,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: brand.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: brand.gold,
                        foregroundColor: brand.navy,
                      ),
                      onPressed: _busy
                          ? null
                          : () => _act(
                              (AdminDashboardController c) => c.startDemo(),
                              confirm: s.demoConfirm,
                              success: s.demoStarted,
                            ),
                      icon: const Icon(Icons.timer_rounded),
                      label: Text(s.demoButton),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: _busy || e.phase == EventPhase.open
                      ? null
                      : () => _act(
                          (AdminDashboardController c) =>
                              c.setManualPhase(EventPhase.open),
                          confirm: s.openNowConfirm,
                        ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(s.openNow),
                ),
                OutlinedButton.icon(
                  onPressed: _busy || e.phase == EventPhase.closed
                      ? null
                      : () => _act(
                          (AdminDashboardController c) =>
                              c.setManualPhase(EventPhase.closed),
                          confirm: s.closeNowConfirm,
                        ),
                  icon: const Icon(Icons.stop_rounded),
                  label: Text(s.closeNow),
                ),
                if (e.manualPhase != null)
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _act(
                            (AdminDashboardController c) =>
                                c.setManualPhase(null),
                          ),
                    icon: const Icon(Icons.event_repeat_rounded),
                    label: Text(s.backToSchedule),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Point « en direct » qui pulse.
class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color, required this.active});

  final Color color;
  final bool active;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_PulsingDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && !reduceMotionOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 18,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) => Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: 8 + 10 * _controller.value,
              height: 8 + 10 * _controller.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(
                  alpha: 0.4 * (1 - _controller.value),
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.data, required this.columns});

  final AdminDashboard data;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final List<_Kpi> kpis = <_Kpi>[
      _Kpi(Icons.how_to_reg_rounded, s.kpiVerified, data.verified, brand.green),
      _Kpi(
        Icons.mark_email_unread_rounded,
        s.kpiPending,
        data.pending,
        brand.gold,
      ),
      _Kpi(
        Icons.hourglass_bottom_rounded,
        s.kpiWaitlisted,
        data.waitlisted,
        brand.blue,
      ),
      _Kpi(
        Icons.sports_esports_rounded,
        s.kpiSessions,
        data.sessions,
        brand.red,
      ),
      _Kpi(Icons.groups_rounded, s.kpiPlayers, data.players, brand.green),
      _Kpi(Icons.star_rounded, s.kpiAverage, data.averageScore, brand.gold),
      _Kpi(
        Icons.track_changes_rounded,
        s.kpiAccuracy,
        data.accuracy,
        brand.blue,
        format: s.percent,
      ),
      _Kpi(
        Icons.timer_rounded,
        s.kpiPlayTime,
        data.playTime.inMinutes,
        brand.red,
        format: (int m) => s.duration(Duration(minutes: m)),
      ),
    ];
    // Hauteur fixe et nombre de colonnes selon la place réelle : une tuile
    // ne descend jamais sous ~140 px de large, le texte ne déborde pas.
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int fit = (constraints.maxWidth / 140).floor().clamp(2, columns);
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: fit,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 128,
          ),
          children: <Widget>[
            for (int i = 0; i < kpis.length; i++)
              FadeSlideIn(
                delay: Duration(milliseconds: 60 * i),
                child: _KpiTile(kpi: kpis[i]),
              ),
          ],
        );
      },
    );
  }
}

@immutable
class _Kpi {
  const _Kpi(this.icon, this.label, this.value, this.color, {this.format});

  final IconData icon;
  final String label;
  final int value;
  final Color color;

  /// Mise en forme de la valeur (nombre simple par défaut).
  final String Function(int value)? format;
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.kpi});

  final _Kpi kpi;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Icon(kpi.icon, color: kpi.color),
            FittedBox(
              child: CountUpText(
                value: kpi.value,
                format: kpi.format ?? s.number,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              kpi.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Histogramme animé des inscriptions des 7 derniers jours.
class _RegistrationsChart extends StatelessWidget {
  const _RegistrationsChart({required this.days});

  final List<DailyCount> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final int max = days.fold<int>(
      1,
      (int m, DailyCount d) => d.count > m ? d.count : m,
    );
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(s.registrationsChart, style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 170,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int i = 0; i < days.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              '${days[i].count}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(
                                begin: 0,
                                end: days[i].count / max,
                              ),
                              duration: Duration(milliseconds: 700 + 80 * i),
                              curve: Curves.easeOutCubic,
                              builder:
                                  (
                                    BuildContext context,
                                    double v,
                                    Widget? child,
                                  ) => Container(
                                    height: 110 * v + 4,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8),
                                      ),
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: <Color>[
                                          theme.colorScheme.primary,
                                          theme.colorScheme.secondary,
                                        ],
                                      ),
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.weekday(days[i].day),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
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

class _GamesCard extends StatelessWidget {
  const _GamesCard({required this.data});

  final AdminDashboard data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(s.gamesSection, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final AdminGameStats g in data.perGame)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  g.code == 'qcm'
                      ? Icons.psychology_alt_rounded
                      : Icons.bolt_rounded,
                  color: theme.colorScheme.tertiary,
                ),
                title: Text(g.title.of(s.language)),
                subtitle: Text(s.gamePlays(g.plays)),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      s.labelValue(s.best, s.number(g.bestScore)),
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      s.labelValue(s.average, s.number(g.averageScore)),
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            const Divider(),
            Text(s.hardestQuestions, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            if (data.hardestQuestions.isEmpty)
              Text(s.noAnswersYet, style: theme.textTheme.bodySmall)
            else
              for (final HardQuestion q in data.hardestQuestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        q.prompt.of(s.language),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: q.successRate / 100,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                        color: q.successRate < 40
                            ? context.statusColors.danger
                            : theme.colorScheme.primary,
                      ),
                      Text(
                        s.successRate(q.successRate, q.answers),
                        style: theme.textTheme.labelSmall,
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
