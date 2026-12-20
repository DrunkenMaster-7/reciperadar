import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import 'illustrations.dart';

/// A frame like an old printed restaurant menu: a double rule, small
/// diamond ornaments in the corners, a handi breaking out of the top edge
/// and a chilli sprig resting on the bottom edge.
/// Holds the home screen's headline, pick and switches.
class MenuCard extends StatelessWidget {
  final Widget child;

  const MenuCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Room for the illustrations that break out of the frame.
      padding: const EdgeInsets.only(top: 40, bottom: 22),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.035),
              border: Border.all(color: AppColors.saffron.withValues(alpha: 0.55)),
              borderRadius: BorderRadius.circular(AppSpace.sm),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width < 400 ? AppSpace.lg : AppSpace.xl,
                vertical: AppSpace.xxl,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.hairline),
                borderRadius: BorderRadius.circular(AppSpace.xs),
              ),
              child: child,
            ),
          ),
          for (final corner in const [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
            Positioned.fill(
              child: Align(
                alignment: corner,
                child: Transform.translate(
                  offset: Offset(corner.x * 4, corner.y * 4),
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(width: 8, height: 8, color: AppColors.saffron),
                  ),
                ),
              ),
            ),
          const Positioned(top: -44, right: AppSpace.xl, child: HandiArt(size: 84)),
          const Positioned(bottom: -22, left: AppSpace.xl, child: ChilliLeafArt(size: 40)),
        ],
      ),
    );
  }
}
