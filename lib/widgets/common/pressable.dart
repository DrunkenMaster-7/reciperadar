import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';

/// Shared touch behaviour for anything that opens something.
///
/// Tracks hover, keyboard focus and press, and hands `active` to its builder
/// so each card decides how to react. Pressing shrinks it slightly and
/// keyboard focus draws a saffron outline, so every kind of input gets feedback.
class Pressable extends StatefulWidget {
  final VoidCallback? onTap;
  final double radius;
  final Widget Function(BuildContext context, bool active) builder;

  const Pressable({
    super.key,
    required this.builder,
    this.onTap,
    this.radius = AppSpace.radius,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(widget.radius);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: ClipRRect(
        borderRadius: shape,
        child: Stack(
          fit: StackFit.expand,
          children: [
            widget.builder(context, _hovered || _focused),
            if (_focused)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: shape,
                  border: Border.all(color: AppColors.saffron, width: 2),
                ),
              ),
            // The touch layer sits on top: taps, hover, focus and the Enter key.
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onHover: (value) => setState(() => _hovered = value),
                onFocusChange: (value) => setState(() => _focused = value),
                onHighlightChanged: (value) => setState(() => _pressed = value),
                splashColor: AppColors.saffron.withValues(alpha: 0.12),
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
