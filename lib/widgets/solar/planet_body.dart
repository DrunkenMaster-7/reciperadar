import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/planet.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';
import '../../utils/format.dart';

/// A planet drawn like a mandala or rangoli stamp: rings, petals and dots.
///
/// The pattern is generated from the planet's name, so every planet is
/// different, always looks the same, and needs no image file.
class PlanetBody extends StatelessWidget {
  final String name;
  final double size;

  const PlanetBody({super.key, required this.name, required this.size});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _MandalaPainter(
          seed: name.codeUnits.fold(7, (a, b) => a * 31 + b) & 0x7fffffff,
          color: AppColors.forPlanet(name),
        ),
      ),
    );
  }
}

class _MandalaPainter extends CustomPainter {
  final int seed;
  final Color color;

  _MandalaPainter({required this.seed, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final random = math.Random(seed);
    final petals = 6 + random.nextInt(7); // 6 to 12
    final dots = 12 + random.nextInt(3) * 6; // 12, 18 or 24
    final filledPetals = random.nextBool();
    final stroke = math.max(1.0, r * 0.045);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;
    final solid = Paint()..color = color;

    // Body and rim.
    canvas.drawCircle(center, r, Paint()..color = Color.lerp(AppColors.ink, color, 0.16)!);
    canvas.drawCircle(center, r - stroke / 2, line);

    // Outer ring of dots.
    for (var i = 0; i < dots; i++) {
      final a = 2 * math.pi * i / dots;
      canvas.drawCircle(center + Offset(math.cos(a), math.sin(a)) * r * 0.82, r * 0.045, solid);
    }

    // Petals.
    final petal = filledPetals ? (Paint()..color = color.withValues(alpha: 0.35)) : line;
    for (var i = 0; i < petals; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(2 * math.pi * i / petals);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, -r * 0.42), width: r * 0.26, height: r * 0.58),
        petal,
      );
      canvas.restore();
    }

    // Core.
    canvas.drawCircle(center, r * 0.2, line);
    canvas.drawCircle(center, r * 0.09, solid);
  }

  @override
  bool shouldRepaint(_MandalaPainter old) => old.seed != seed || old.color != color;
}

/// A tappable planet: the body, a count badge and its name underneath.
/// On hover it grows a little and its name turns saffron.
class PlanetButton extends StatefulWidget {
  static const double slotWidth = 128;

  final Planet planet;
  final double size;
  final VoidCallback onTap;

  const PlanetButton({super.key, required this.planet, required this.size, required this.onTap});

  @override
  State<PlanetButton> createState() => _PlanetButtonState();
}

class _PlanetButtonState extends State<PlanetButton> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final planet = widget.planet;
    final count = planet.recipes.length;

    return Semantics(
      button: true,
      label: '${planet.name}, $count ${count == 1 ? 'dish' : 'dishes'}',
      excludeSemantics: true,
      child: SizedBox(
        width: PlanetButton.slotWidth,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHover: (value) => setState(() => _active = value),
            onFocusChange: (value) => setState(() => _active = value),
            borderRadius: BorderRadius.circular(AppSpace.radius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: _active ? 1.08 : 1,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  child: SizedBox.square(
                    dimension: widget.size,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Hero(tag: planet.heroTag, child: PlanetBody(name: planet.name, size: widget.size)),
                        Positioned(top: -2, right: -6, child: _CountBadge(count: count)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  planet.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label.copyWith(color: _active ? AppColors.saffron : AppColors.cream),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How many dishes a planet holds, like a notification badge.
class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(AppSpace.sm),
      ),
      child: Text(twoDigits(count), style: AppType.label.copyWith(color: AppColors.ink, letterSpacing: 0.5)),
    );
  }
}
