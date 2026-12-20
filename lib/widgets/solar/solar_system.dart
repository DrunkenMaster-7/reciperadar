import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/planet.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../common/measure_size.dart';
import 'celestial.dart';
import 'planet_body.dart';

/// The home screen's centrepiece: the Sun / Moon with one planet per orbit.
///
/// Hierarchy is distance: the closest orbit holds the best fit for this
/// moment, and each orbit further out is a step less relevant. The inner
/// orbits are the "best for tonight" tier; the rest are "further out".
///
/// - Phone: a poster. The Sun / Moon at the top, its switch right under it,
///   then the headline and controls ([header]), then planets zigzagging
///   down rings that radiate from the same sun. Scrolling = travelling out.
/// - Laptop: the Sun / Moon rests on the right edge, planets zigzag left.
/// - Planets fly out when the screen opens or the choice changes, then
///   gently bob. Reduced motion turns movement off.
class SolarSystem extends StatefulWidget {
  final List<Planet> planets;
  final bool night;
  final VoidCallback onToggleNight;
  final ValueChanged<Planet> onPlanetTap;
  final bool anchorRight; // true on laptops
  final String nearLabel;
  final String farLabel;

  /// Phone only: the headline and controls, placed between sun and planets.
  final Widget? header;

  const SolarSystem({
    super.key,
    required this.planets,
    required this.night,
    required this.onToggleNight,
    required this.onPlanetTap,
    required this.anchorRight,
    required this.nearLabel,
    required this.farLabel,
    this.header,
  });

  @override
  State<SolarSystem> createState() => _SolarSystemState();
}

class _SolarSystemState extends State<SolarSystem> with TickerProviderStateMixin {
  final _motion = _Motion();
  late final Ticker _ticker = createTicker((elapsed) => _motion.seconds = elapsed.inMicroseconds / 1e6);
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..addListener(() => _motion.intro = _intro.value);
  bool _reduceMotion = false;
  double _headerHeight = 320; // replaced by the real height after the first frame

  @override
  void initState() {
    super.initState();
    _intro.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _intro.value = 1;
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(SolarSystem old) {
    super.didUpdateWidget(old);
    final before = old.planets.map((p) => p.heroTag).toList();
    final after = widget.planets.map((p) => p.heroTag).toList();
    if (!listEquals(before, after) && !_reduceMotion) _intro.forward(from: 0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _intro.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => widget.anchorRight
          ? _laptop(Size(constraints.maxWidth, constraints.maxHeight))
          : _phone(constraints.maxWidth),
    );
  }

  // ── Laptop ─────────────────────────────────────────────────────────────

  Widget _laptop(Size size) {
    final w = size.width;
    final h = size.height;
    final count = widget.planets.length;
    const minSpacing = 54.0;
    const edge = 72.0; // half a planet slot plus a margin, so nothing is cut off
    // The outermost orbit has to fit between the sun and the left edge,
    // so the disc shrinks when there are many planets or little room.
    final fitRadius = (w - edge - 96 - math.max(0, count - 1) * minSpacing) / 1.87;
    final r = math.min(math.min(h * 0.26, 200.0), fitRadius).clamp(80.0, 200.0); // disc radius
    final center = Offset(w - r * 0.45, h * 0.44);
    final firstOrbit = r * 1.42 + 96;
    final room = center.dx - edge - firstOrbit;
    // The switch sits in the bottom-right corner, under the sun. Planets
    // stay above it, so a lower planet can never cover it.
    const pillHeight = 44.0;
    final pillTop = h - pillHeight - 8;
    final halfSpan = math.min(center.dy - 70, pillTop - 72 - center.dy);
    final spacing = (room / math.max(1, count - 1)).clamp(minSpacing, 100.0);
    final layout = _Layout.build(
      center: center,
      axisAngle: math.pi,
      sunRadius: r,
      firstOrbit: firstOrbit,
      spacing: spacing,
      halfSpan: halfSpan,
      planetSize: 72,
      count: count,
      // steeper zigzag, so the nearest planets clear the upright labels
      maxAngle: 48,
    );

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        ..._sky(layout),
        _body(layout),
        Positioned(
          right: 16,
          top: pillTop,
          child: SwitchPill(night: widget.night, onTap: widget.onToggleNight),
        ),
        _planets(layout),
      ],
    );
  }

  // ── Phone ──────────────────────────────────────────────────────────────

  Widget _phone(double w) {
    final r = math.min(w * 0.25, 118.0); // disc radius
    final bodyHalf = r * Celestial.boxPerRadius / 2;
    final center = Offset(w / 2, bodyHalf + 8);
    final pillTop = center.dy + bodyHalf + 4;
    final headerTop = pillTop + 44 + 16;
    // A clear band between the menu card and the first planet holds the
    // "Best for ..." label, so it never sits on top of the card's text.
    const labelBand = 120.0;
    final firstOrbit = headerTop + _headerHeight + labelBand - center.dy;
    final layout = _Layout.build(
      center: center,
      axisAngle: math.pi / 2,
      sunRadius: r,
      firstOrbit: firstOrbit,
      spacing: 104,
      halfSpan: math.min(w / 2 - 72, 240),
      planetSize: 64,
      count: widget.planets.length,
      // extra room before the outer tier, for the "Further out" label
      tierGap: 48,
      nearLabelRadius: firstOrbit - labelBand + 32,
      // two faint rings close to the body, so the rings read as radiating from it
      haloRings: [r * 1.6, r * 1.85],
    );
    final height = layout.orbitRadii.isEmpty ? headerTop + _headerHeight + 48 : center.dy + layout.orbitRadii.last + 96;

    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          ..._sky(layout),
          _body(layout),
          Positioned(
            top: pillTop,
            left: 0,
            right: 0,
            child: Center(child: SwitchPill(night: widget.night, onTap: widget.onToggleNight)),
          ),
          if (widget.header != null)
            Positioned(
              top: headerTop,
              left: 20,
              right: 20,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: MeasureSize(
                    onChange: (size) {
                      if ((size.height - _headerHeight).abs() > 1) setState(() => _headerHeight = size.height);
                    },
                    child: widget.header!,
                  ),
                ),
              ),
            ),
          _planets(layout),
        ],
      ),
    );
  }

  // ── Shared pieces ──────────────────────────────────────────────────────

  List<Widget> _sky(_Layout layout) => [
        // Stars brighten at night.
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: widget.night ? 1 : 0.4,
            duration: const Duration(milliseconds: 1200),
            child: const RepaintBoundary(child: CustomPaint(painter: _StarsPainter())),
          ),
        ),
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _RingsPainter(
                center: layout.center,
                orbits: layout.orbitRadii,
                halo: layout.haloRings,
                tierSplit: layout.tierSplit,
              ),
            ),
          ),
        ),
        // On laptops the axis is horizontal, so labels stand upright like
        // book spines and fit in the narrow gap between two orbits.
        _AxisLabel(
          at: layout.pointOnAxis(layout.nearLabelRadius),
          text: widget.nearLabel,
          highlight: true,
          vertical: widget.anchorRight,
        ),
        if (layout.tierSplit < widget.planets.length)
          _AxisLabel(
            at: layout.pointOnAxis(layout.farLabelRadius),
            text: widget.farLabel,
            vertical: widget.anchorRight,
          ),
      ];

  Widget _body(_Layout layout) {
    final half = layout.sunRadius * Celestial.boxPerRadius / 2;
    return Positioned(
      left: layout.center.dx - half,
      top: layout.center.dy - half,
      width: half * 2,
      height: half * 2,
      child: Celestial(night: widget.night, onToggle: widget.onToggleNight),
    );
  }

  Widget _planets(_Layout layout) => Positioned.fill(
        child: Flow(
          delegate: _OrbitFlow(motion: _motion, slots: layout.slots, center: layout.center),
          children: [
            for (var i = 0; i < widget.planets.length; i++)
              PlanetButton(
                planet: widget.planets[i],
                size: layout.slots[i].planetSize,
                onTap: () => widget.onPlanetTap(widget.planets[i]),
              ),
          ],
        ),
      );
}

/// Everything that changes over time. Only the Flow listens, so nothing
/// else rebuilds while planets move.
class _Motion extends ChangeNotifier {
  double _seconds = 0;
  double _intro = 0; // 0 to 1 while planets fly out

  double get seconds => _seconds;
  double get intro => _intro;

  set seconds(double value) {
    _seconds = value;
    notifyListeners();
  }

  set intro(double value) {
    _intro = value;
    notifyListeners();
  }
}

class _Slot {
  final double angle;
  final double radius;
  final double planetSize;
  final int order;

  const _Slot(this.angle, this.radius, this.planetSize, this.order);
}

/// Orbit geometry: one planet per orbit, zigzagging either side of the axis.
class _Layout {
  final Offset center;
  final double axisAngle;
  final double sunRadius;
  final List<double> orbitRadii;
  final List<double> haloRings;
  final List<_Slot> slots;
  final int tierSplit;
  final double? _nearLabelRadius;

  const _Layout(this.center, this.axisAngle, this.sunRadius, this.orbitRadii, this.haloRings, this.slots,
      this.tierSplit, this._nearLabelRadius);

  double get bodyEdge => sunRadius * Celestial.boxPerRadius / 2;
  double get nearLabelRadius =>
      _nearLabelRadius ?? (orbitRadii.isEmpty ? bodyEdge + 24 : (bodyEdge + orbitRadii.first) / 2);
  double get farLabelRadius =>
      tierSplit < orbitRadii.length ? (orbitRadii[tierSplit - 1] + orbitRadii[tierSplit]) / 2 : 0;

  Offset pointOnAxis(double radius) => center + Offset(math.cos(axisAngle), math.sin(axisAngle)) * radius;

  factory _Layout.build({
    required Offset center,
    required double axisAngle,
    required double sunRadius,
    required double firstOrbit,
    required double spacing,
    required double halfSpan,
    required double planetSize,
    required int count,
    List<double> haloRings = const [],
    double tierGap = 0,
    double? nearLabelRadius,
    double maxAngle = 40, // degrees either side of the axis
  }) {
    final split = count <= 3 ? count : 3;
    final radii = [for (var k = 0; k < count; k++) firstOrbit + k * spacing + (k >= split ? tierGap : 0)];
    final slots = <_Slot>[
      for (var k = 0; k < count; k++)
        _Slot(
          // Alternate sides of the axis, as far out as the screen allows.
          axisAngle + (k.isEven ? 1 : -1) * math.min(maxAngle * math.pi / 180, math.asin((halfSpan / radii[k]).clamp(0.0, 1.0))),
          radii[k],
          planetSize + 4 * (3 - k).clamp(0, 3), // the closest planets read a little larger
          k,
        ),
    ];
    return _Layout(center, axisAngle, sunRadius, radii, haloRings, slots, split, nearLabelRadius);
  }
}

/// Moves each planet to its place every frame, with a gentle bob.
class _OrbitFlow extends FlowDelegate {
  final _Motion motion;
  final List<_Slot> slots;
  final Offset center;

  _OrbitFlow({required this.motion, required this.slots, required this.center}) : super(repaint: motion);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) => constraints.loosen();

  @override
  void paintChildren(FlowPaintingContext context) {
    for (var i = 0; i < context.childCount; i++) {
      final slot = slots[i];
      final t = ((motion.intro - slot.order * 0.08) / 0.5).clamp(0.0, 1.0);
      final out = Curves.easeOutBack.transform(t);
      final bob = 0.012 * math.sin(motion.seconds * 2 * math.pi / 10 + slot.order * 1.3);
      final angle = slot.angle + bob;
      final position = center + Offset(math.cos(angle), math.sin(angle)) * slot.radius * out;
      context.paintChild(
        i,
        opacity: t,
        transform: Matrix4.translationValues(
          position.dx - PlanetButton.slotWidth / 2,
          position.dy - slot.planetSize / 2,
          0,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitFlow old) => old.slots != slots || old.center != center;
}

/// A small label on the system's axis, e.g. "BEST FOR THE EVENING".
/// Centred on its point; set upright (vertical) on laptops.
class _AxisLabel extends StatelessWidget {
  final Offset at;
  final String text;
  final bool highlight;
  final bool vertical;

  const _AxisLabel({required this.at, required this.text, this.highlight = false, this.vertical = false});

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text.toUpperCase(),
      textAlign: TextAlign.center,
      maxLines: vertical ? 1 : 2,
      style: AppType.label.copyWith(color: highlight ? AppColors.saffron : AppColors.muted),
    );
    return Positioned(
      left: at.dx,
      top: at.dy,
      child: IgnorePointer(
        child: FractionalTranslation(
          translation: const Offset(-0.5, -0.5),
          child: vertical ? RotatedBox(quarterTurns: 3, child: label) : SizedBox(width: 240, child: label),
        ),
      ),
    );
  }
}

/// A fixed scatter of stars.
class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(11);
    final star = Paint()..color = AppColors.cream.withValues(alpha: 0.3);
    final count = (size.width * size.height / 9000).clamp(60, 220).round();
    for (var i = 0; i < count; i++) {
      final p = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
      canvas.drawCircle(p, random.nextDouble() * 1.1 + 0.3, star);
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => false;
}

/// Dotted orbits: saffron for the inner tier, faint for the rest,
/// plus faint halo rings around the body.
class _RingsPainter extends CustomPainter {
  final Offset center;
  final List<double> orbits;
  final List<double> halo;
  final int tierSplit;

  _RingsPainter({required this.center, required this.orbits, required this.halo, required this.tierSplit});

  void _dotted(Canvas canvas, double r, double gap, double dotRadius, Paint paint) {
    final n = (2 * math.pi * r / gap).round();
    for (var i = 0; i < n; i++) {
      final a = 2 * math.pi * i / n;
      canvas.drawCircle(center + Offset(math.cos(a), math.sin(a)) * r, dotRadius, paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final faint = Paint()..color = AppColors.cream.withValues(alpha: 0.14);
    for (final r in halo) {
      _dotted(canvas, r, 10, 0.9, faint);
    }
    final near = Paint()..color = AppColors.saffron.withValues(alpha: 0.5);
    for (var k = 0; k < orbits.length; k++) {
      _dotted(canvas, orbits[k], k < tierSplit ? 6 : 9, k < tierSplit ? 1.1 : 0.9, k < tierSplit ? near : faint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.center != center || old.tierSplit != tierSplit || !listEquals(old.orbits, orbits) || !listEquals(old.halo, halo);
}
