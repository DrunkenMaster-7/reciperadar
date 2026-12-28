import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';

/// The centre of the system: one body that is both Sun and Moon.
///
/// By day it is a golden sun with embroidered flame rays. Switching to
/// night does not swap pictures: a shadow slides across the disc like a
/// lunar phase, the rays draw back in, the gold cools to silver, craters
/// surface and stitched stars appear. The change itself shows what happened.
///
/// Inspired by embroidered sun and moon textiles, a sun and crescent
/// drawn as one face, and close-up photos of the moon's terminator.
class Celestial extends StatefulWidget {
  final bool night;
  final VoidCallback onToggle;

  const Celestial({super.key, required this.night, required this.onToggle});

  /// The body's box is this many times its disc radius (room for the rays).
  static const double boxPerRadius = 2.84;

  @override
  State<Celestial> createState() => _CelestialState();
}

class _CelestialState extends State<Celestial> with TickerProviderStateMixin {
  late final AnimationController _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: widget.night ? 1 : 0,
  );
  late final Animation<double> _eased = CurvedAnimation(parent: _phase, curve: Curves.easeInOutCubic);
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 90));
  bool _reduceMotion = false;
  bool _hovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void didUpdateWidget(Celestial old) {
    super.didUpdateWidget(old);
    if (old.night == widget.night) return;
    final target = widget.night ? 1.0 : 0.0;
    if (_reduceMotion) {
      _phase.value = target;
    } else {
      _phase.animateTo(target);
    }
  }

  @override
  void dispose() {
    _phase.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.night ? 'Moon. Night menu is on. Switch to day menu.' : 'Sun. Day menu is on. Switch to night menu.',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onToggle,
          child: AnimatedScale(
            scale: _hovered ? 1.03 : 1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            child: RepaintBoundary(
              child: SizedBox.expand(
                child: CustomPaint(painter: _CelestialPainter(phase: _eased, spin: _spin)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "☾ SWITCH TO NIGHT": says what tapping the body will do, before the tap.
class SwitchPill extends StatefulWidget {
  final bool night;
  final VoidCallback onTap;

  const SwitchPill({super.key, required this.night, required this.onTap});

  @override
  State<SwitchPill> createState() => _SwitchPillState();
}

class _SwitchPillState extends State<SwitchPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.night ? 'Switch to day menu' : 'Switch to night menu';
    final color = _hovered ? AppColors.saffron : AppColors.cream;

    return Material(
      color: AppColors.ink.withValues(alpha: 0.85),
      shape: StadiumBorder(side: BorderSide(color: color.withValues(alpha: 0.6))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap, // the switch itself plays the sound
        onHover: (value) => setState(() => _hovered = value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.night ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 16, color: color),
              const SizedBox(width: AppSpace.sm),
              // Shrinks with an ellipsis rather than ever pushing past the pill.
              Flexible(
                child: Text(
                  text.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CelestialPainter extends CustomPainter {
  final Animation<double> phase; // 0 = sun, 1 = moon
  final Animation<double> spin; // slow turn of the rays and halo

  _CelestialPainter({required this.phase, required this.spin}) : super(repaint: Listenable.merge([phase, spin]));

  static const _gold = Color(0xFFE9A23B);
  static const _deepGold = Color(0xFFB8561A);
  static const _thread = Color(0xFFF7D58E);
  static const _midSilver = Color(0xFFBFC8DA);
  static const _deepSilver = Color(0xFF8E9AB2);

  Offset _polar(Offset c, double radius, double angle) => c + Offset(math.cos(angle), math.sin(angle)) * radius;

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / Celestial.boxPerRadius;
    final turn = spin.value * 2 * math.pi;
    final rim = Color.lerp(_thread, AppColors.moonlight, t)!;

    // 1. A stitched halo of dots around the sun. It fades away at night,
    //    so the moon sits alone and calm.
    final halo = Paint()..color = rim.withValues(alpha: 0.5 * (1 - t));
    for (var i = 0; t < 1 && i < 72; i++) {
      canvas.drawCircle(_polar(c, r * 1.36, turn * 0.5 + 2 * math.pi * i / 72), math.max(0.8, r * 0.011), halo);
    }

    // 2. Flame rays, long and short in turn. They draw back in at night.
    if (t < 1) {
      final fade = 1 - t;
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r * 0.01)
        ..color = _thread.withValues(alpha: 0.6 * fade);
      for (var i = 0; i < 24; i++) {
        final long = i.isEven;
        final a = turn + 2 * math.pi * i / 24;
        final width = long ? 0.075 : 0.055;
        final base = r * 1.03;
        final end = base + (r * (long ? 1.33 : 1.18) - base) * fade;
        final mid = (base + end) / 2;
        final ray = Path()
          ..moveTo(_polar(c, base, a - width).dx, _polar(c, base, a - width).dy)
          ..quadraticBezierTo(_polar(c, mid, a + 0.03).dx, _polar(c, mid, a + 0.03).dy, _polar(c, end, a + 0.02).dx, _polar(c, end, a + 0.02).dy)
          ..quadraticBezierTo(_polar(c, mid, a + width * 0.8).dx, _polar(c, mid, a + width * 0.8).dy, _polar(c, base, a + width).dx, _polar(c, base, a + width).dy)
          ..close();
        canvas.drawPath(ray, Paint()..color = Color.lerp(_gold, _deepGold, long ? 0.0 : 0.45)!.withValues(alpha: fade));
        canvas.drawPath(ray, edge);
      }
    }

    // 3. The lit part of the disc. At night a shadow circle is cut away,
    //    leaving a half moon. Nothing is drawn on the dark side, so there is
    //    no outline of a full circle around the moon.
    final disc = Rect.fromCircle(center: c, radius: r);
    var lit = Path()..addOval(disc);
    if (t > 0) {
      final shadowCenter = c + Offset(r * (2.3 - 1.35 * t), r * (-0.45 + 0.37 * t));
      final shadow = Path()..addOval(Rect.fromCircle(center: shadowCenter, radius: r * 1.02));
      lit = Path.combine(PathOperation.difference, lit, shadow);
    }
    canvas.drawPath(
      lit,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.35),
          colors: [
            Color.lerp(_thread, AppColors.moonlight, t)!,
            Color.lerp(_gold, _midSilver, t)!,
            Color.lerp(_deepGold, _deepSilver, t)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(disc),
    );

    canvas.save();
    canvas.clipPath(lit);

    // 4. Surface: fine granules (sun texture by day, moon dust by night),
    //    a ring of stitches by day, and craters that surface at night.
    final random = math.Random(3);
    final grain = Paint()..color = Color.lerp(_deepGold, _deepSilver, t)!.withValues(alpha: 0.35);
    for (var i = 0; i < 170; i++) {
      final d = r * math.sqrt(random.nextDouble());
      final a = random.nextDouble() * 2 * math.pi;
      canvas.drawCircle(_polar(c, d, a), r * (0.006 + random.nextDouble() * 0.012), grain);
    }
    final stitch = Paint()..color = rim.withValues(alpha: 0.55 * (1 - t));
    for (var i = 0; t < 1 && i < 60; i++) {
      canvas.drawCircle(_polar(c, r * 0.87, 2 * math.pi * i / 60), math.max(0.7, r * 0.009), stitch);
    }
    if (t > 0) {
      final craterFill = Paint()..color = _deepSilver.withValues(alpha: 0.35 * t);
      final craterRim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, r * 0.012)
        ..color = AppColors.moonlight.withValues(alpha: 0.5 * t);
      const craters = [(-0.42, -0.3, 0.13), (-0.55, 0.25, 0.09), (-0.2, 0.5, 0.11), (-0.62, -0.05, 0.06), (-0.1, -0.6, 0.07)];
      for (final (x, y, radius) in craters) {
        final p = c + Offset(x, y) * r;
        canvas.drawCircle(p, r * radius, craterFill);
        canvas.drawCircle(p, r * radius, craterRim);
      }
    }
    canvas.restore();

    // 6. A stitched edge around the lit shape only.
    canvas.drawPath(
      lit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, r * 0.02)
        ..color = rim.withValues(alpha: 0.75),
    );

    // 7. Four-point stitched stars around the moon.
    if (t > 0) {
      const stars = [(1.2, -2.3, 0.09), (1.34, -1.6, 0.05), (1.22, 2.45, 0.07), (1.3, 3.0, 0.04), (1.15, 1.75, 0.06), (0.95, -0.7, 0.05)];
      final starPaint = Paint()..color = AppColors.moonlight.withValues(alpha: t);
      for (final (distance, angle, scale) in stars) {
        final p = _polar(c, r * distance, angle);
        final s = r * scale * t;
        final star = Path()
          ..moveTo(p.dx, p.dy - s)
          ..quadraticBezierTo(p.dx, p.dy, p.dx + s, p.dy)
          ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + s)
          ..quadraticBezierTo(p.dx, p.dy, p.dx - s, p.dy)
          ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - s)
          ..close();
        canvas.drawPath(star, starPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_CelestialPainter old) => old.phase != phase || old.spin != spin;
}
