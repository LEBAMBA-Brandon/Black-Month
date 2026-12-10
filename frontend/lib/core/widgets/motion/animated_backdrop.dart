import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'motion.dart';

/// Fond vivant mais discret : trois halos aux couleurs de la marque qui
/// dérivent lentement. Un seul contrôleur, un seul `CustomPaint`, isolé dans
/// un `RepaintBoundary` : le contenu au-dessus n'est jamais repeint.
class AnimatedBackdrop extends StatefulWidget {
  const AnimatedBackdrop({super.key, required this.child, this.intensity = 1});

  final Widget child;

  /// 0 → 1 : opacité des halos (plus fort sur l'écran d'attente).
  final double intensity;

  @override
  State<AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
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
    final bool dark = theme.brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) => CustomPaint(
              painter: _HaloPainter(
                t: _controller.value,
                base: theme.colorScheme.surface,
                colors: <Color>[brand.green, brand.gold, brand.red],
                opacity: (dark ? 0.22 : 0.16) * widget.intensity,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter({
    required this.t,
    required this.base,
    required this.colors,
    required this.opacity,
  });

  final double t;
  final Color base;
  final List<Color> colors;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final double radius = size.longestSide * 0.55;
    for (int i = 0; i < colors.length; i++) {
      final double phase = 2 * math.pi * (t + i / colors.length);
      final Offset center = Offset(
        size.width * (0.5 + 0.38 * math.cos(phase + i)),
        size.height * (0.5 + 0.32 * math.sin(phase * (i.isEven ? 1 : -1))),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              colors[i].withValues(alpha: opacity),
              colors[i].withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.base != base ||
      oldDelegate.opacity != opacity;
}
