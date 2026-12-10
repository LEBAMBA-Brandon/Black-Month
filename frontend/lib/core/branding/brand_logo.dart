import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Logo de Black Month Science : un atome.
///
/// - Médaillon bleu marine cerclé de blanc et noyau rouge : Royaume-Uni ;
/// - trois orbites vert, or et bleu : Gabon.
///
/// Dessiné en vectoriel (`CustomPainter`) : net à toutes les tailles, sans
/// image à télécharger. Avec [spin], les orbites tournent lentement.
class BrandLogo extends StatefulWidget {
  const BrandLogo({
    super.key,
    this.size = 48,
    this.spin = false,
    this.semanticLabel,
  });

  final double size;
  final bool spin;
  final String? semanticLabel;

  @override
  State<BrandLogo> createState() => _BrandLogoState();
}

class _BrandLogoState extends State<BrandLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void initState() {
    super.initState();
    _syncSpin();
  }

  @override
  void didUpdateWidget(BrandLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSpin();
  }

  void _syncSpin() {
    // Respecte le réglage « réduire les animations » du système.
    final bool reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (widget.spin && !reduceMotion) {
      _controller.repeat();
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
    final BrandColors brand = context.brand;
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) => CustomPaint(
              painter: BrandLogoPainter(
                brand: brand,
                rotation: _controller.value * 2 * math.pi,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Peintre du logo, réutilisé par l'intro animée (paramètre [progress]).
class BrandLogoPainter extends CustomPainter {
  const BrandLogoPainter({
    required this.brand,
    this.rotation = 0,
    this.progress = 1,
  });

  final BrandColors brand;

  /// Rotation des orbites, en radians.
  final double rotation;

  /// 0 → 1 : apparition (médaillon, puis orbites tracées, puis noyau).
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.shortestSide / 2;
    final Offset c = size.center(Offset.zero);
    final double badge = Curves.easeOutBack.transform(
      (progress / 0.35).clamp(0, 1),
    );

    // Médaillon et liseré blanc.
    canvas.drawCircle(c, r * badge, Paint()..color = brand.navy);
    canvas.drawCircle(
      c,
      r * 0.94 * badge,
      Paint()
        ..color = brand.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05,
    );

    // Orbites : ellipses à 0°, 60° et 120°, tracées progressivement.
    final double orbits = ((progress - 0.25) / 0.55).clamp(0, 1);
    final List<Color> colors = <Color>[brand.green, brand.gold, brand.blue];
    final Rect ellipse = Rect.fromCenter(
      center: Offset.zero,
      width: r * 1.5,
      height: r * 0.56,
    );
    for (int i = 0; i < 3; i++) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(rotation + i * math.pi / 3);
      canvas.drawArc(
        ellipse,
        -math.pi / 2,
        2 * math.pi * orbits,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.09,
      );
      canvas.restore();
    }

    // Noyau rouge cerclé de blanc.
    final double core = Curves.elasticOut.transform(
      ((progress - 0.7) / 0.3).clamp(0, 1),
    );
    canvas.drawCircle(c, r * 0.2 * core, Paint()..color = brand.white);
    canvas.drawCircle(c, r * 0.14 * core, Paint()..color = brand.red);
  }

  @override
  bool shouldRepaint(BrandLogoPainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.progress != progress ||
      oldDelegate.brand != brand;
}

/// Logo + nom de l'événement, pour les en-têtes.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.logoSize = 36});

  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        BrandLogo(size: logoSize),
        SizedBox(width: logoSize * 0.3),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Black Month',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              Text(
                'SCIENCE',
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
