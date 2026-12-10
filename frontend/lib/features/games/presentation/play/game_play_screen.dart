import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../../core/widgets/motion/animated_backdrop.dart';
import '../../../../core/widgets/motion/motion.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/game_models.dart';
import '../games_strings.dart';
import 'game_play_controller.dart';
import 'game_result_view.dart';

/// Une partie de Quiz ou de QCM.
class GamePlayScreen extends ConsumerWidget {
  const GamePlayScreen({super.key, required this.gameCode});

  final String gameCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GamePlayState state = ref.watch(gamePlayControllerProvider(gameCode));
    final GamePlayController controller = ref.read(
      gamePlayControllerProvider(gameCode).notifier,
    );
    final AppStrings s = context.s;

    return Scaffold(
      body: AnimatedBackdrop(
        intensity: 0.7,
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: switch (state) {
              GameLoading() => AppLoadingView(
                key: const ValueKey<String>('loading'),
                label: s.startingGame,
              ),
              GameFailed(:final AppFailure failure) => Column(
                key: const ValueKey<String>('failed'),
                children: <Widget>[
                  const _BackToGamesBar(),
                  Expanded(
                    child: AppErrorView(
                      error: failure,
                      onRetry: controller.restart,
                    ),
                  ),
                ],
              ),
              GamePlaying() => _PlayingView(
                key: const ValueKey<String>('playing'),
                state: state,
                controller: controller,
              ),
              GameFinishing() => AppLoadingView(
                key: const ValueKey<String>('finishing'),
                label: s.calculatingResult,
              ),
              GameOver(:final GameResult result) => GameResultView(
                key: const ValueKey<String>('over'),
                result: result,
                onPlayAgain: controller.restart,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _BackToGamesBar extends StatelessWidget {
  const _BackToGamesBar();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => context.go(RoutePaths.games),
        icon: const Icon(Icons.arrow_back_rounded),
        label: Text(context.s.backToGames),
      ),
    );
  }
}

class _PlayingView extends StatelessWidget {
  const _PlayingView({
    super.key,
    required this.state,
    required this.controller,
  });

  final GamePlaying state;
  final GamePlayController controller;

  Future<void> _confirmQuit(BuildContext context) async {
    final AppStrings s = context.s;
    final bool quit =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: Text(s.quitQuestion),
            content: Text(s.quitMessage),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.keepPlaying),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(s.quit),
              ),
            ],
          ),
        ) ??
        false;
    if (quit) await controller.quit();
  }

  /// Clavier (ordinateur) : 1-4 pour choisir, Entrée pour continuer.
  Map<ShortcutActivator, VoidCallback> _shortcuts() {
    final List<GameChoice> choices = state.question.choices;
    return <ShortcutActivator, VoidCallback>{
      for (int i = 0; i < choices.length && i < 4; i++)
        SingleActivator(
          LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i),
        ): () =>
            controller.answer(choices[i].id),
      const SingleActivator(LogicalKeyboardKey.enter): () => controller.next(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings s = context.s;
    final bool revealed = state.revealed;
    return CallbackShortcuts(
      bindings: _shortcuts(),
      child: Focus(
        autofocus: true,
        child: ResponsiveCenter(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _TopBar(state: state, onQuit: () => _confirmQuit(context)),
              const SizedBox(height: 12),
              _ProgressDots(state: state),
              const SizedBox(height: 20),
              Center(
                child: _QuestionTimer(
                  key: ValueKey<String>(state.question.id),
                  duration: state.round.timePerQuestion,
                  running: !revealed && !state.submitting,
                  onTimeUp: () => controller.answer(null),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                transitionBuilder: (Widget child, Animation<double> a) =>
                    SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0.25, 0),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: a,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: FadeTransition(opacity: a, child: child),
                    ),
                child: _QuestionCard(
                  key: ValueKey<String>(state.question.id),
                  text: state.question.prompt.of(s.language),
                ),
              ),
              const SizedBox(height: 20),
              if (state.answerError != null) ...<Widget>[
                FormErrorMessage(message: s.answerFailed),
                const SizedBox(height: 12),
              ],
              _Choices(state: state, onChoose: controller.answer),
              AnimatedSize(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                child: revealed
                    ? Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: _FeedbackPanel(
                          outcome: state.outcome!,
                          onNext: controller.next,
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.onQuit});

  final GamePlaying state;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: s.quitGame,
          onPressed: onQuit,
          icon: const Icon(Icons.close_rounded),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            s.questionOf(state.index + 1, state.total),
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (state.streak >= 2) ...<Widget>[
          PopOnChange(
            trigger: state.streak,
            child: Chip(
              avatar: Icon(
                Icons.local_fire_department_rounded,
                color: context.brand.red,
              ),
              label: Text(s.streakLabel(state.streak)),
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 8),
        ],
        PopOnChange(
          trigger: state.score,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.star_rounded,
                    size: 20,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    s.number(state.score),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Une pastille par question : faite (verte/rouge), en cours, à venir.
class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.state});

  final GamePlaying state;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        for (int i = 0; i < state.total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i < state.index || (i == state.index && state.revealed)
                    ? scheme.primary
                    : (i == state.index
                          ? scheme.secondary
                          : scheme.surfaceContainerHighest),
              ),
            ),
          ),
      ],
    );
  }
}

/// Chrono circulaire : vert, puis or, puis rouge dans les 3 dernières
/// secondes. À zéro, la réponse « temps écoulé » part au serveur.
class _QuestionTimer extends StatefulWidget {
  const _QuestionTimer({
    super.key,
    required this.duration,
    required this.running,
    required this.onTimeUp,
  });

  final Duration duration;
  final bool running;
  final VoidCallback onTimeUp;

  @override
  State<_QuestionTimer> createState() => _QuestionTimerState();
}

class _QuestionTimerState extends State<_QuestionTimer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) widget.onTimeUp();
    });
    if (widget.running) _controller.forward();
  }

  @override
  void didUpdateWidget(_QuestionTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.running && _controller.isAnimating) {
      _controller.stop();
    } else if (widget.running &&
        !_controller.isAnimating &&
        !_controller.isCompleted) {
      // Réponse non partie (réseau) : le chrono reprend où il s'était arrêté.
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BrandColors brand = context.brand;
    final int totalSeconds = widget.duration.inSeconds;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double left = 1 - _controller.value;
        final int seconds = (left * totalSeconds).ceil();
        final Color color = seconds <= 3
            ? brand.red
            : (left < 0.5 ? brand.gold : brand.green);
        return Semantics(
          label: context.s.secondsLeft(seconds),
          child: SizedBox.square(
            dimension: 84,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CircularProgressIndicator(
                  value: left,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
                Center(
                  child: Text(
                    '$seconds',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool large = WindowSize.of(context) != WindowSize.compact;
    return Card(
      elevation: 3,
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: EdgeInsets.all(large ? 32 : 22),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style:
              (large
                      ? theme.textTheme.headlineSmall
                      : theme.textTheme.titleLarge)
                  ?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
        ),
      ),
    );
  }
}

/// Réponses : deux gros boutons Vrai / Faux pour le quiz, quatre choix
/// lettrés pour le QCM (en grille sur grand écran).
class _Choices extends StatelessWidget {
  const _Choices({required this.state, required this.onChoose});

  final GamePlaying state;
  final void Function(String? choiceId) onChoose;

  _ChoiceLook _lookOf(GameChoice choice) {
    final AnswerOutcome? outcome = state.outcome;
    if (outcome == null) {
      return state.selectedChoiceId == choice.id
          ? _ChoiceLook.pending
          : _ChoiceLook.idle;
    }
    if (choice.id == outcome.correctChoiceId) return _ChoiceLook.correct;
    if (choice.id == state.selectedChoiceId) return _ChoiceLook.wrong;
    return _ChoiceLook.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    final List<GameChoice> choices = state.question.choices;
    final bool locked = state.revealed || state.submitting;
    final bool trueFalse = state.round.kind == GameKind.quiz;
    final bool grid =
        !trueFalse && WindowSize.of(context) != WindowSize.compact;

    final List<Widget> buttons = <Widget>[
      for (int i = 0; i < choices.length; i++)
        FadeSlideIn(
          key: ValueKey<String>('${state.question.id}-${choices[i].id}'),
          delay: Duration(milliseconds: 80 * i),
          child: _ChoiceButton(
            choice: choices[i],
            badge: trueFalse ? null : String.fromCharCode(65 + i),
            icon: trueFalse
                ? (choices[i].id == 'true'
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined)
                : null,
            look: _lookOf(choices[i]),
            tall: trueFalse,
            onTap: locked ? null : () => onChoose(choices[i].id),
          ),
        ),
    ];

    if (trueFalse || grid) {
      final List<Widget> rows = <Widget>[];
      for (int i = 0; i < buttons.length; i += 2) {
        rows.add(
          Row(
            children: <Widget>[
              Expanded(child: buttons[i]),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < buttons.length
                    ? buttons[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      }
      return Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            rows[i],
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < buttons.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 10),
          buttons[i],
        ],
      ],
    );
  }
}

enum _ChoiceLook { idle, pending, correct, wrong, dimmed }

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.choice,
    required this.look,
    required this.onTap,
    this.badge,
    this.icon,
    this.tall = false,
  });

  final GameChoice choice;
  final _ChoiceLook look;
  final VoidCallback? onTap;
  final String? badge;
  final IconData? icon;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final StatusColors status = context.statusColors;
    final AppStrings s = context.s;

    final (Color bg, Color fg, Color border) = switch (look) {
      _ChoiceLook.idle => (
        scheme.surfaceContainerLow,
        scheme.onSurface,
        scheme.outlineVariant,
      ),
      _ChoiceLook.pending => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.primary,
      ),
      _ChoiceLook.correct => (status.success, status.onSuccess, status.success),
      _ChoiceLook.wrong => (status.danger, status.onDanger, status.danger),
      _ChoiceLook.dimmed => (
        scheme.surfaceContainerLow.withValues(alpha: 0.5),
        scheme.onSurface.withValues(alpha: 0.45),
        scheme.outlineVariant.withValues(alpha: 0.4),
      ),
    };

    Widget button = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 2),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: tall ? 26 : 16,
            ),
            child: Row(
              mainAxisAlignment: tall
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: <Widget>[
                if (badge != null) ...<Widget>[
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: fg.withValues(alpha: 0.12),
                    child: Text(
                      badge!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                if (icon != null) ...<Widget>[
                  Icon(icon, color: fg, size: 28),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    choice.label.of(s.language),
                    style:
                        (tall
                                ? theme.textTheme.titleLarge
                                : theme.textTheme.titleMedium)
                            ?.copyWith(color: fg, fontWeight: FontWeight.w700),
                  ),
                ),
                if (look == _ChoiceLook.pending) ...<Widget>[
                  const SizedBox(width: 10),
                  SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                ],
                if (look == _ChoiceLook.correct) ...<Widget>[
                  const SizedBox(width: 10),
                  Icon(Icons.check_rounded, color: fg),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (look == _ChoiceLook.correct) {
      button = PopOnChange(trigger: look, child: button);
    } else if (look == _ChoiceLook.wrong) {
      button = _Shake(child: button);
    }
    return Semantics(
      button: true,
      selected: look == _ChoiceLook.pending,
      child: button,
    );
  }
}

/// Secousse horizontale (mauvaise réponse).
class _Shake extends StatelessWidget {
  const _Shake({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotionOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (BuildContext context, double t, Widget? child) =>
          Transform.translate(
            offset: Offset(10 * math.sin(t * math.pi * 6) * (1 - t), 0),
            child: child,
          ),
      child: child,
    );
  }
}

/// Verdict + explication, puis « Suivante ».
class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({required this.outcome, required this.onNext});

  final AnswerOutcome outcome;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final StatusColors status = context.statusColors;
    final AppStrings s = context.s;
    final (String title, IconData icon, Color color) = outcome.correct
        ? (s.correct, Icons.check_circle_rounded, status.success)
        : (outcome.timedOut
              ? (s.timeUp, Icons.timer_off_rounded, status.warning)
              : (s.wrong, Icons.cancel_rounded, status.danger));

    return FadeSlideIn(
      offset: const Offset(0, 0.3),
      child: Card(
        color: theme.colorScheme.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, color: color, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (outcome.points > 0)
                    PopOnChange(
                      trigger: outcome.points,
                      child: Text(
                        s.pointsGained(outcome.points),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                outcome.explanation.of(s.language),
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                autofocus: true,
                onPressed: onNext,
                icon: Icon(
                  outcome.isLast
                      ? Icons.emoji_events_rounded
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(outcome.isLast ? s.seeResults : s.next),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
