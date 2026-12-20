import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

// Line illustrations for RecipeRadar, drawn in code like ink sketches:
// a brass handi with rising steam, a ladle, a chilli with a curry leaf,
// and a spoon and fork. No image files, so they stay sharp at any size
// and take their colours from the theme.

/// A handi, the round-bellied Indian cooking pot, with steam rising.
/// The steam drifts slowly, as if something is cooking right now.
class HandiArt extends StatefulWidget {
  final double size;
  final bool steam;

  const HandiArt({super.key, this.size = 84, this.steam = true});

  @override
  State<HandiArt> createState() => _HandiArtState();
}

class _HandiArtState extends State<HandiArt> with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.steam || MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _HandiPainter(drift: _drift, steam: widget.steam),
        ),
      ),
    );
  }
}

class _HandiPainter extends CustomPainter {
  final Animation<double> drift;
  final bool steam;

  _HandiPainter({required this.drift, required this.steam}) : super(repaint: drift);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.4, s * 0.024)
      ..color = AppColors.saffron;

    // Body: a round belly under a narrow neck.
    final body = Path()
      ..moveTo(p(0.24, 0.47).dx, p(0.24, 0.47).dy)
      ..cubicTo(p(0.06, 0.62).dx, p(0.06, 0.62).dy, p(0.22, 0.93).dx, p(0.22, 0.93).dy, p(0.5, 0.93).dx, p(0.5, 0.93).dy)
      ..cubicTo(p(0.78, 0.93).dx, p(0.78, 0.93).dy, p(0.94, 0.62).dx, p(0.94, 0.62).dy, p(0.76, 0.47).dx, p(0.76, 0.47).dy);
    canvas.drawPath(body, Paint()..color = AppColors.saffron.withValues(alpha: 0.12));
    canvas.drawPath(body, line);

    // Rim and lid with a knob.
    canvas.drawOval(Rect.fromLTRB(0.2 * s, 0.42 * s, 0.8 * s, 0.5 * s), line);
    final lid = Path()
      ..moveTo(p(0.27, 0.44).dx, p(0.27, 0.44).dy)
      ..quadraticBezierTo(p(0.5, 0.26).dx, p(0.5, 0.26).dy, p(0.73, 0.44).dx, p(0.73, 0.44).dy);
    canvas.drawPath(lid, line);
    canvas.drawCircle(p(0.5, 0.32), s * 0.03, line);

    // Ring handles.
    canvas.drawCircle(p(0.13, 0.56), s * 0.045, line);
    canvas.drawCircle(p(0.87, 0.56), s * 0.045, line);

    // A band of dots, like hammered brass.
    final dot = Paint()..color = AppColors.turmeric;
    for (var i = 0; i < 9; i++) {
      final x = 0.24 + i * 0.065;
      final y = 0.66 + 0.03 * math.sin(math.pi * (x - 0.24) / 0.52);
      canvas.drawCircle(p(x, y), s * 0.012, dot);
    }

    // Steam: three curls rising and fading.
    if (!steam) return;
    final phase = drift.value * 2 * math.pi;
    for (var k = 0; k < 3; k++) {
      final x0 = 0.38 + k * 0.12;
      final wisp = Path();
      for (var i = 0; i <= 20; i++) {
        final t = i / 20;
        final x = x0 + 0.035 * math.sin(phase + k * 2.1 + t * 2 * math.pi);
        final y = 0.24 - t * 0.24;
        if (i == 0) {
          wisp.moveTo(x * s, y * s);
        } else {
          wisp.lineTo(x * s, y * s);
        }
      }
      canvas.drawPath(
        wisp,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.max(1, s * 0.016)
          ..color = AppColors.cream.withValues(alpha: 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(_HandiPainter old) => old.steam != steam;
}

/// A ladle, for the ingredients section.
class LadleArt extends StatelessWidget {
  final double size;

  const LadleArt({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: _LadlePainter()));
}

class _LadlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.4, s * 0.05)
      ..color = AppColors.saffron;
    canvas.drawLine(Offset(0.15 * s, 0.12 * s), Offset(0.58 * s, 0.6 * s), line);
    canvas.drawCircle(Offset(0.12 * s, 0.09 * s), s * 0.04, line);
    final bowl = Rect.fromCircle(center: Offset(0.7 * s, 0.72 * s), radius: s * 0.2);
    canvas.drawArc(bowl, -0.3, math.pi + 0.6, false, line);
    canvas.drawLine(Offset(0.52 * s, 0.67 * s), Offset(0.88 * s, 0.78 * s), line);
  }

  @override
  bool shouldRepaint(_LadlePainter old) => false;
}

/// A green chilli with a curry leaf: a small ornament for card edges.
class ChilliLeafArt extends StatelessWidget {
  final double size;

  const ChilliLeafArt({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size(size * 1.4, size), painter: _ChilliLeafPainter()));
}

class _ChilliLeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.3, h * 0.04);

    // Chilli: a long curved pod with a stem.
    final chilli = Path()
      ..moveTo(0.18 * h, 0.35 * h)
      ..quadraticBezierTo(0.65 * h, 0.2 * h, 1.2 * h, 0.75 * h)
      ..quadraticBezierTo(0.62 * h, 0.42 * h, 0.2 * h, 0.5 * h)
      ..close();
    canvas.drawPath(chilli, Paint()..color = AppColors.kumkum.withValues(alpha: 0.35));
    canvas.drawPath(chilli, line..color = AppColors.kumkum);
    canvas.drawLine(Offset(0.18 * h, 0.42 * h), Offset(0.06 * h, 0.3 * h), line..color = AppColors.henna);

    // Curry leaf with its midrib.
    canvas.save();
    canvas.translate(0.55 * h, 0.72 * h);
    canvas.rotate(-0.5);
    final leaf = Rect.fromCenter(center: Offset.zero, width: 0.6 * h, height: 0.26 * h);
    canvas.drawOval(leaf, Paint()..color = AppColors.henna.withValues(alpha: 0.3));
    canvas.drawOval(leaf, line..color = AppColors.henna);
    canvas.drawLine(Offset(-0.3 * h, 0), Offset(0.3 * h, 0), line..strokeWidth = math.max(1, h * 0.025));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChilliLeafPainter old) => false;
}

/// A spoon and fork, crossed.
class SpoonForkArt extends StatelessWidget {
  final double size;

  const SpoonForkArt({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: _SpoonForkPainter()));
}

class _SpoonForkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.3, s * 0.05)
      ..color = AppColors.saffron;
    // Spoon
    canvas.drawLine(Offset(0.2 * s, 0.9 * s), Offset(0.66 * s, 0.36 * s), line);
    canvas.save();
    canvas.translate(0.74 * s, 0.24 * s);
    canvas.rotate(-0.86);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 0.36 * s, height: 0.22 * s), line);
    canvas.restore();
    // Fork
    canvas.drawLine(Offset(0.8 * s, 0.9 * s), Offset(0.36 * s, 0.38 * s), line);
    for (final dx in [-0.07, 0.0, 0.07]) {
      canvas.drawLine(Offset((0.3 + dx) * s, 0.36 * s), Offset((0.22 + dx) * s, 0.12 * s), line);
    }
  }

  @override
  bool shouldRepaint(_SpoonForkPainter old) => false;
}

/// A dotted rule with a small diamond in the middle, like a printed menu.
class MenuDivider extends StatelessWidget {
  final String? label;

  const MenuDivider({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    final rule = Expanded(
      child: CustomPaint(size: const Size.fromHeight(2), painter: _DottedRulePainter()),
    );
    final label = this.label;
    return Row(
      children: [
        rule,
        const SizedBox(width: 10),
        if (label != null)
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'PlexMono',
              fontWeight: FontWeight.w500,
              fontSize: 12,
              letterSpacing: 2,
              color: AppColors.saffron,
            ),
          )
        else
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(width: 7, height: 7, color: AppColors.saffron),
          ),
        const SizedBox(width: 10),
        rule,
      ],
    );
  }
}

class _DottedRulePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = AppColors.saffron.withValues(alpha: 0.5);
    for (double x = 1; x < size.width; x += 6) {
      canvas.drawCircle(Offset(x, size.height / 2), 1, dot);
    }
  }

  @override
  bool shouldRepaint(_DottedRulePainter old) => false;
}
