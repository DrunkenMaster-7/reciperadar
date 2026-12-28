import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// The pot at the centre of Cook mode. It shows how far along you are
/// without a single number, so a cook glancing over from the stove reads
/// their progress at once:
///
/// - [fill]: how much you've gathered. Each ingredient raises the level.
/// - [heat]: how far through the steps you are. The flame grows, the
///   surface starts to bubble, and more steam rises as you near the end.
/// - [drops]: raise it by one to drop an ingredient in. A small piece falls
///   into the pot and rings spread across the surface.
/// - [colour]: the dish's own pigment (a planet colour), so a dal and a
///   green curry look different in the pot.
///
/// Drawn in code like the other illustrations: a brass handi on a clay
/// chulha. Everything holds still when the device asks for reduced motion.
class CookingPot extends StatefulWidget {
  final double size;
  final double fill;
  final double heat;
  final int drops;
  final Color colour;
  final bool done;

  const CookingPot({
    super.key,
    required this.size,
    required this.fill,
    required this.heat,
    required this.drops,
    required this.colour,
    this.done = false,
  });

  @override
  State<CookingPot> createState() => _CookingPotState();
}

class _CookingPotState extends State<CookingPot> with TickerProviderStateMixin {
  // A slow loop for flame, bubbles and steam.
  late final AnimationController _life = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  // One drop: falls, then ripples.
  late final AnimationController _drop = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  // Level and heat glide to new values instead of jumping.
  late final AnimationController _ease = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late double _fromFill = widget.fill, _fromHeat = widget.heat;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _life.stop();
      _ease.value = 1;
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void didUpdateWidget(CookingPot old) {
    super.didUpdateWidget(old);
    if (old.fill != widget.fill || old.heat != widget.heat) {
      final t = Curves.easeOutCubic.transform(_ease.value);
      _fromFill = _lerp(_fromFill, old.fill, t);
      _fromHeat = _lerp(_fromHeat, old.heat, t);
      if (_still) {
        _ease.value = 1;
      } else {
        _ease.forward(from: 0);
      }
    }
    if (widget.drops > old.drops && !_still) _drop.forward(from: 0);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void dispose() {
    _life.dispose();
    _drop.dispose();
    _ease.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_life, _drop, _ease]),
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_ease.value);
            return CustomPaint(
              size: Size.square(widget.size),
              painter: _PotPainter(
                fill: _lerp(_fromFill, widget.fill, t),
                heat: widget.done ? 1 : _lerp(_fromHeat, widget.heat, t),
                life: _life.value,
                drop: _drop.isAnimating ? _drop.value : -1,
                colour: widget.colour,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PotPainter extends CustomPainter {
  final double fill, heat, life, drop;
  final Color colour;

  _PotPainter({required this.fill, required this.heat, required this.life, required this.drop, required this.colour});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final phase = life * 2 * math.pi;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1.5, s * 0.014)
      ..color = AppColors.saffron;

    // --- Chulha: a clay stove with a flame that grows with the heat.
    final stove = RRect.fromRectAndRadius(Rect.fromLTRB(0.22 * s, 0.86 * s, 0.78 * s, 0.97 * s), Radius.circular(s * 0.02));
    canvas.drawRRect(stove, Paint()..color = AppColors.clay.withValues(alpha: 0.22));
    canvas.drawRRect(stove, line..color = AppColors.clay);
    // The stove mouth.
    canvas.drawArc(Rect.fromLTRB(0.42 * s, 0.89 * s, 0.58 * s, 1.03 * s), math.pi, math.pi, false, line);

    if (heat > 0) {
      for (var k = 0; k < 5; k++) {
        final x = 0.33 + k * 0.085;
        final flicker = 0.75 + 0.25 * math.sin(phase * 3 + k * 1.7);
        final h = (0.04 + 0.07 * heat) * flicker;
        const w = 0.028;
        final tongue = Path()
          ..moveTo(p(x - w, 0.86).dx, p(x - w, 0.86).dy)
          ..quadraticBezierTo(p(x - w * 0.6, 0.86 - h * 0.6).dx, p(x, 0.86 - h * 0.6).dy, p(x, 0.86 - h).dx, p(x, 0.86 - h).dy)
          ..quadraticBezierTo(p(x + w * 0.6, 0.86 - h * 0.6).dx, p(x, 0.86 - h * 0.6).dy, p(x + w, 0.86).dx, p(x + w, 0.86).dy)
          ..close();
        canvas.drawPath(tongue, Paint()..color = (k.isEven ? AppColors.saffron : AppColors.turmeric).withValues(alpha: 0.55 + 0.4 * heat));
      }
      // Warm glow on the pot's underside.
      canvas.drawOval(
        Rect.fromLTRB(0.28 * s, 0.74 * s, 0.72 * s, 0.9 * s),
        Paint()
          ..color = AppColors.saffron.withValues(alpha: 0.18 * heat)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.04),
      );
    }

    // --- The handi: a round belly under a wide open mouth.
    const rimY = 0.4;
    final body = Path()
      ..moveTo(p(0.25, rimY + 0.02).dx, p(0.25, rimY + 0.02).dy)
      ..cubicTo(p(0.04, 0.56).dx, p(0.04, 0.56).dy, p(0.18, 0.86).dx, p(0.18, 0.86).dy, p(0.5, 0.86).dx, p(0.5, 0.86).dy)
      ..cubicTo(p(0.82, 0.86).dx, p(0.82, 0.86).dy, p(0.96, 0.56).dx, p(0.96, 0.56).dy, p(0.75, rimY + 0.02).dx, p(0.75, rimY + 0.02).dy);
    canvas.drawPath(body, Paint()..color = const Color(0xFF2A211B));
    canvas.drawPath(body, Paint()..color = AppColors.saffron.withValues(alpha: 0.1));

    // Brass shine: a soft highlight on the left of the belly.
    canvas.save();
    canvas.clipPath(body);
    canvas.drawOval(
      Rect.fromLTRB(0.16 * s, 0.5 * s, 0.38 * s, 0.78 * s),
      Paint()
        ..color = AppColors.cream.withValues(alpha: 0.07)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
    );
    canvas.restore();
    canvas.drawPath(body, line..color = AppColors.saffron);

    // Hammered dots and a band, like the Week 1 handi.
    final dot = Paint()..color = AppColors.turmeric;
    for (var i = 0; i < 11; i++) {
      final x = 0.22 + i * 0.056;
      final y = 0.66 + 0.035 * math.sin(math.pi * (x - 0.22) / 0.56);
      canvas.drawCircle(p(x, y), s * 0.009, dot);
    }

    // Ring handles.
    canvas.drawCircle(p(0.12, 0.52), s * 0.038, line);
    canvas.drawCircle(p(0.88, 0.52), s * 0.038, line);

    // --- Inside the mouth: the food, seen from slightly above.
    final mouth = Rect.fromLTRB(0.22 * s, (rimY - 0.045) * s, 0.78 * s, (rimY + 0.045) * s);
    canvas.drawOval(mouth, Paint()..color = const Color(0xFF120E0B));
    if (fill > 0) {
      // The surface sits lower when there is little in the pot.
      final inset = (1 - fill) * 0.1;
      final surface = Rect.fromLTRB(
        (0.22 + inset) * s,
        (rimY - 0.045 + inset * 0.35 + 0.012) * s,
        (0.78 - inset) * s,
        (rimY + 0.045 - inset * 0.15) * s,
      );
      canvas.drawOval(surface, Paint()..color = Color.lerp(colour, const Color(0xFF14110F), 0.35)!);
      canvas.drawOval(
        surface.deflate(surface.height * 0.18),
        Paint()..color = colour.withValues(alpha: 0.35 + 0.3 * fill),
      );

      // Bubbles, more of them as the heat rises.
      final bubbles = (heat * 9).round();
      final rng = math.Random(7);
      for (var i = 0; i < bubbles; i++) {
        final bx = surface.left + surface.width * (0.15 + rng.nextDouble() * 0.7);
        final by = surface.top + surface.height * (0.3 + rng.nextDouble() * 0.4);
        final grow = (life * (1.5 + i * 0.13) + rng.nextDouble()) % 1;
        canvas.drawCircle(
          Offset(bx, by),
          s * 0.012 * grow,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(1, s * 0.005)
            ..color = AppColors.cream.withValues(alpha: 0.55 * (1 - grow)),
        );
      }

      // Rings from the last drop.
      if (drop > 0.35) {
        final r = (drop - 0.35) / 0.65;
        for (var k = 0; k < 2; k++) {
          final rr = (r - k * 0.2).clamp(0.0, 1.0);
          if (rr == 0) continue;
          canvas.drawOval(
            Rect.fromCenter(center: surface.center, width: surface.width * 0.9 * rr, height: surface.height * 0.9 * rr),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = math.max(1, s * 0.006)
              ..color = AppColors.cream.withValues(alpha: 0.6 * (1 - rr)),
          );
        }
      }
    }
    canvas.drawOval(mouth, line..color = AppColors.saffron);

    // The falling piece: a small spice-coloured nugget dropping into the mouth.
    if (drop >= 0 && drop <= 0.4) {
      final t = Curves.easeIn.transform(drop / 0.4);
      final y = (0.02 + t * (rimY - 0.02)) * s;
      canvas.drawCircle(Offset(0.5 * s, y), s * 0.022, Paint()..color = AppColors.turmeric);
      canvas.drawCircle(Offset(0.47 * s, y - s * 0.03 * (1 - t)), s * 0.012, Paint()..color = AppColors.henna);
    }

    // --- Steam: from a faint wisp to a full plume as the dish nears done.
    if (heat > 0) {
      final wisps = 2 + (heat * 3).round();
      final height = 0.1 + 0.24 * heat;
      for (var k = 0; k < wisps; k++) {
        final x0 = 0.5 + (k - (wisps - 1) / 2) * 0.08;
        final wisp = Path();
        for (var i = 0; i <= 24; i++) {
          final t = i / 24;
          final x = x0 + 0.03 * math.sin(phase + k * 1.9 + t * 2 * math.pi);
          final y = rimY - 0.05 - t * height;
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
            ..strokeWidth = math.max(1, s * 0.012)
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [AppColors.cream.withValues(alpha: 0.5), AppColors.cream.withValues(alpha: 0)],
            ).createShader(Rect.fromLTRB(0, (rimY - 0.05 - height) * s, s, (rimY - 0.05) * s)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PotPainter old) =>
      old.fill != fill || old.heat != heat || old.life != life || old.drop != drop || old.colour != colour;
}

/// A one-time burst of spice-coloured specks when a dish is finished.
/// Like a pinch of colour thrown at a celebration. Skipped entirely when
/// the device asks for reduced motion.
class SpiceBurst extends StatefulWidget {
  final double size;

  const SpiceBurst({super.key, required this.size});

  @override
  State<SpiceBurst> createState() => _SpiceBurstState();
}

class _SpiceBurstState extends State<SpiceBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_burst.isAnimating && _burst.value == 0) _burst.forward();
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _burst,
          builder: (context, _) => CustomPaint(
            size: Size.square(widget.size),
            painter: _BurstPainter(_burst.value),
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;

  _BurstPainter(this.t);

  static const _colours = [
    AppColors.saffron,
    AppColors.turmeric,
    AppColors.kumkum,
    AppColors.henna,
    AppColors.lotus,
    AppColors.peacock,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0 || t == 1) return;
    final c = Offset(size.width / 2, size.height * 0.42);
    final rng = math.Random(3);
    final ease = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 42; i++) {
      final angle = rng.nextDouble() * 2 * math.pi;
      final reach = size.width * (0.22 + rng.nextDouble() * 0.32) * ease;
      final fall = size.height * 0.12 * t * t; // a little gravity
      final pos = c + Offset(math.cos(angle) * reach, math.sin(angle) * reach + fall);
      final paint = Paint()..color = _colours[i % _colours.length].withValues(alpha: (1 - t) * 0.9);
      final r = size.width * (0.006 + rng.nextDouble() * 0.01);
      if (i % 3 == 0) {
        // Petal-like specks between the round ones.
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle + t * 3);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 3, height: r * 1.4), paint);
        canvas.restore();
      } else {
        canvas.drawCircle(pos, r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
