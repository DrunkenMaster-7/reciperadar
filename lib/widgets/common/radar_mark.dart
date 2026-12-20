import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// The RecipeRadar mark: two rings, a crosshair and a sweeping beam.
///
/// It is the brand sign in the header, and a still, faint version sits behind
/// photos while they load. "Scanning for recipes" is what the app does, so
/// the mark doubles as its loading signal.
///
/// The sweep stops when the device asks for reduced motion.
class RadarMark extends StatefulWidget {
  final double size;
  final Color color;
  final bool animate;

  const RadarMark({
    super.key,
    this.size = 28,
    this.color = AppColors.saffron,
    this.animate = true,
  });

  @override
  State<RadarMark> createState() => _RadarMarkState();
}

class _RadarMarkState extends State<RadarMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.animate || reduceMotion) {
      _sweep.stop();
      _sweep.value = 0.15; // a still beam, pointing up and to the right
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _sweep,
          builder: (context, _) => CustomPaint(
            painter: _RadarPainter(
              angle: _sweep.value * 2 * math.pi,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double angle;
  final Color color;

  _RadarPainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.45);

    // Rings and crosshair.
    canvas.drawCircle(center, radius - 0.5, ring);
    canvas.drawCircle(center, radius * 0.55, ring);
    canvas.drawLine(center.translate(-radius, 0), center.translate(radius, 0), ring);
    canvas.drawLine(center.translate(0, -radius), center.translate(0, radius), ring);

    // The beam: a quarter-circle wedge that fades out behind its leading edge.
    const wedge = math.pi / 2;
    final beam = Paint()
      ..shader = SweepGradient(
        endAngle: wedge,
        colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.55)],
        transform: GradientRotation(angle - wedge),
      ).createShader(rect);
    canvas.drawArc(rect, angle - wedge, wedge, true, beam);

    // Leading edge, and one "found" blip.
    final edge = center.translate(radius * math.cos(angle), radius * math.sin(angle));
    canvas.drawLine(center, edge, Paint()..color = color..strokeWidth = 1.2);
    canvas.drawCircle(
      center.translate(radius * 0.42, -radius * 0.38),
      size.shortestSide * 0.06,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RadarPainter old) => old.angle != angle || old.color != color;
}
