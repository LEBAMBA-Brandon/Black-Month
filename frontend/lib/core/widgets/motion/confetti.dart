import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'motion.dart';

/// Pluie de confettis aux couleurs de la marque, jouée une fois (record,
/// fin de partie, ouverture des jeux). Ne capte aucun clic.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, this.play = true, this.particles = 90});

  final bool play;
  final int particles;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final List<_Piece> _pieces = _generate(widget.particles);

  static List<_Piece> _generate(int count) {
    final math.Random random = math.Random();
    return List<_Piece>.generate(
      count,
      (int i) => _Piece(
        x: random.nextDouble(),
        delay: random.nextDouble() * 0.35,
        speed: 0.7 + random.nextDouble() * 0.6,
        drift: (random.nextDouble() - 0.5) * 0.3,
        spin: (random.nextDouble() - 0.5) * 14,
        size: 6 + random.nextDouble() * 7,
        colorIndex: i,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.play && !reduceMotionOf(context) && !_controller.isAnimating) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = context.brand.festive;
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) =>
              _controller.isDismissed || _controller.isCompleted
              ? const SizedBox.expand()
              : CustomPaint(
                  size: Size.infinite,
                  painter: _ConfettiPainter(
                    t: _controller.value,
                    pieces: _pieces,
                    colors: colors,
                  ),
                ),
        ),
      ),
    );
  }
}

@immutable
class _Piece {
  const _Piece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.drift,
    required this.spin,
    required this.size,
    required this.colorIndex,
  });

  final double x;
  final double delay;
  final double speed;
  final double drift;
  final double spin;
  final double size;
  final int colorIndex;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.t,
    required this.pieces,
    required this.colors,
  });

  final double t;
  final List<_Piece> pieces;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    for (final _Piece p in pieces) {
      final double local = ((t - p.delay) / (1 - p.delay)).clamp(0, 1);
      if (local <= 0) continue;
      final double y = -0.1 + local * p.speed * 1.2;
      final double x =
          p.x + p.drift * local + 0.03 * math.sin(local * 12 + p.x * 9);
      final double fade = local > 0.8 ? (1 - local) / 0.2 : 1;
      canvas
        ..save()
        ..translate(x * size.width, y * size.height)
        ..rotate(p.spin * local);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.5,
          ),
          const Radius.circular(1.5),
        ),
        Paint()
          ..color = colors[p.colorIndex % colors.length].withValues(
            alpha: fade,
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}
