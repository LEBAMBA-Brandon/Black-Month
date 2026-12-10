import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/branding/brand_logo.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/preferences/preferences_controller.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion/animated_backdrop.dart';
import '../../../core/widgets/motion/confetti.dart';
import '../../../core/widgets/motion/motion.dart';
import '../../games/presentation/games_strings.dart';
import '../../waiting_room/domain/event_status.dart';
import '../../waiting_room/presentation/event_status_controller.dart';

/// Clé d'une ouverture de l'événement : l'intro se rejoue si l'admin
/// relance une démo (nouvelle date d'ouverture).
String introKeyFor(EventStatus status) =>
    status.opensAt.toUtc().toIso8601String();

/// Intro animée jouée une fois à l'ouverture des jeux (~6 s, passable) :
/// le logo se dessine, le titre monte mot par mot, puis confettis.
///
/// Une seule `AnimationController` découpée en `Interval` : toute la
/// séquence est synchronisée et ne coûte qu'un ticker.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6200),
  );
  Timer? _autoContinue;
  bool _celebrate = false;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      // Confettis quand « Les jeux sont ouverts ! » apparaît.
      if (!_celebrate && _controller.value > 0.72) {
        setState(() => _celebrate = true);
      }
    });
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _autoContinue = Timer(const Duration(seconds: 4), _finish);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed) {
      // Animations réduites : on montre directement l'état final.
      if (reduceMotionOf(context)) {
        _controller.value = 1;
        _celebrate = true;
      } else {
        unawaited(_controller.forward());
      }
    }
  }

  @override
  void dispose() {
    _autoContinue?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (_leaving || !mounted) return;
    _leaving = true;
    _autoContinue?.cancel();
    final EventStatus? status = ref.read(eventStatusControllerProvider).value;
    if (status != null) {
      ref
          .read(preferencesControllerProvider.notifier)
          .markIntroSeen(introKeyFor(status));
    }
    context.go(RoutePaths.games);
  }

  Animation<double> _interval(
    double begin,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) => CurvedAnimation(
    parent: _controller,
    curve: Interval(begin, end, curve: curve),
  );

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final BrandColors brand = context.brand;
    final List<String> words = s.introTitle.split(' ');

    return Scaffold(
      body: AnimatedBackdrop(
        intensity: 1.6,
        child: Stack(
          children: <Widget>[
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _DrawnLogo(animation: _interval(0, 0.3)),
                        const SizedBox(height: 28),
                        _Reveal(
                          animation: _interval(0.22, 0.38),
                          child: Text(
                            s.introPresents.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelLarge?.copyWith(
                              letterSpacing: 4,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 14,
                          children: <Widget>[
                            for (int i = 0; i < words.length; i++)
                              _Reveal(
                                animation: _interval(
                                  0.34 + i * 0.07,
                                  0.52 + i * 0.07,
                                  Curves.easeOutBack,
                                ),
                                offset: 0.6,
                                child: _GradientText(
                                  words[i],
                                  colors: <Color>[
                                    brand.green,
                                    brand.gold,
                                    brand.red,
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _Reveal(
                          animation: _interval(0.55, 0.7),
                          child: Text(
                            s.introSubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        ScaleTransition(
                          scale: _interval(0.72, 0.86, Curves.elasticOut),
                          child: Chip(
                            avatar: Icon(
                              Icons.celebration_rounded,
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                            backgroundColor:
                                theme.colorScheme.secondaryContainer,
                            label: Text(
                              s.introGo,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _Reveal(
                          animation: _interval(0.82, 1),
                          child: FilledButton.icon(
                            onPressed: _finish,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(s.introStart),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_celebrate) const Positioned.fill(child: ConfettiOverlay()),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextButton.icon(
                    onPressed: _finish,
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(s.skip),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le logo se dessine : médaillon, orbites tracées, noyau qui rebondit.
class _DrawnLogo extends StatelessWidget {
  const _DrawnLogo({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final BrandColors brand = context.brand;
    return SizedBox.square(
      dimension: 150,
      child: AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? child) => CustomPaint(
          painter: BrandLogoPainter(
            brand: brand,
            progress: animation.value,
            rotation: (1 - animation.value) * -1.2,
          ),
        ),
      ),
    );
  }
}

/// Fondu + montée, piloté par une portion de la séquence.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.child,
    this.offset = 0.3,
  });

  final Animation<double> animation;
  final Widget child;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, offset),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

/// Grand titre en dégradé vert → or → rouge.
class _GradientText extends StatelessWidget {
  const _GradientText(this.text, {required this.colors});

  final String text;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) =>
          LinearGradient(colors: colors).createShader(bounds),
      child: Text(
        text,
        style: theme.textTheme.displayMedium?.copyWith(
          fontWeight: FontWeight.w900,
          height: 1.1,
        ),
      ),
    );
  }
}
