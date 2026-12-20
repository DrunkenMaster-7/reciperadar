import 'package:material_ui/material_ui.dart';

import '../../theme/app_space.dart';

/// Centres content in a column no wider than [AppSpace.maxContent],
/// with side margins, so wide screens never stretch edge to edge.
class Contained extends StatelessWidget {
  final Widget child;

  const Contained({super.key, required this.child});

  /// Where the contained column starts, for layouts that need to line up with it.
  static double leftEdge(double screenWidth) {
    final gutter = AppSpace.gutter(screenWidth >= AppSpace.wideBreakpoint);
    final column = (screenWidth - gutter * 2).clamp(0.0, AppSpace.maxContent);
    return (screenWidth - column) / 2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final left = leftEdge(constraints.maxWidth);
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: left),
          child: child,
        );
      },
    );
  }
}
