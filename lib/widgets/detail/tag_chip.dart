import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';

/// A small outlined tag, e.g. CHICKEN or INDIAN (the brief's "category tags").
class TagChip extends StatelessWidget {
  final String label;
  final Widget? leading;
  final Color color;

  const TagChip({super.key, required this.label, this.leading, this.color = AppColors.saffron});

  @override
  Widget build(BuildContext context) {
    final icon = leading;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md - 2, vertical: AppSpace.xs + 2),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(AppSpace.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[icon, const SizedBox(width: AppSpace.sm)],
          Text(label.toUpperCase(), style: AppType.label.copyWith(color: color)),
        ],
      ),
    );
  }
}
