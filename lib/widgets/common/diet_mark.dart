import 'package:material_ui/material_ui.dart';

import '../../models/diet.dart';
import '../../theme/app_colors.dart';

/// The veg / non-veg mark from Indian food packaging: a square outline with
/// a green dot (veg) or a brown triangle (non-veg). People recognise it
/// instantly, so it needs no explanation. Drawn on a cream tile so it stays
/// clear on dark photos.
class DietMark extends StatelessWidget {
  final Diet diet;
  final double size;

  const DietMark({super.key, required this.diet, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: diet.label,
      child: CustomPaint(
        size: Size.square(size),
        painter: _DietMarkPainter(isVeg: diet == Diet.veg),
      ),
    );
  }
}

class _DietMarkPainter extends CustomPainter {
  final bool isVeg;

  _DietMarkPainter({required this.isVeg});

  static const Color _green = Color(0xFF1E8E3E);
  static const Color _brown = Color(0xFF8B3A1A);

  @override
  void paint(Canvas canvas, Size size) {
    final color = isVeg ? _green : _brown;
    final s = size.shortestSide;
    final tile = Offset.zero & size;
    final center = tile.center;

    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, Radius.circular(s * 0.15)),
      Paint()..color = AppColors.cream,
    );
    canvas.drawRect(
      tile.deflate(s * 0.14),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.09
        ..color = color,
    );

    final symbol = Paint()..color = color;
    final r = s * 0.2;
    if (isVeg) {
      canvas.drawCircle(center, r, symbol);
    } else {
      final triangle = Path()
        ..moveTo(center.dx, center.dy - r)
        ..lineTo(center.dx + r, center.dy + r * 0.75)
        ..lineTo(center.dx - r, center.dy + r * 0.75)
        ..close();
      canvas.drawPath(triangle, symbol);
    }
  }

  @override
  bool shouldRepaint(_DietMarkPainter old) => old.isVeg != isVeg;
}
