import 'package:material_ui/material_ui.dart';

import '../../services/cues.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';

/// Week 2 stretch goal: filter chips above the grid.
///
/// The chips are the same food groups as the "Categories" planets
/// (Vegetarian, Chicken, Meat, Desserts...), so the grid and the solar
/// system speak one language. Each chip wears its planet's pigment as a
/// small dot, so it is recognised from the home screen.
/// One row that scrolls sideways on phones instead of wrapping into a wall.
class GroupChips extends StatelessWidget {
  final List<String> groups;
  final String? selected; // null = every group
  final ValueChanged<String?> onChanged;

  const GroupChips({super.key, required this.groups, required this.selected, required this.onChanged});

  void _pick(String? group) {
    if (group == selected) return;
    Cues.toggle();
    onChanged(group);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _Chip(label: 'All', selected: selected == null, onTap: () => _pick(null)),
          for (final group in groups) ...[
            const SizedBox(width: AppSpace.sm),
            _Chip(
              label: group,
              dot: AppColors.forPlanet(group),
              selected: selected == group,
              onTap: () => _pick(group),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color? dot;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, required this.onTap, this.dot});

  @override
  Widget build(BuildContext context) {
    final dot = this.dot;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.cream : Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: selected ? AppColors.cream : AppColors.hairline),
          borderRadius: BorderRadius.circular(AppSpace.xs),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dot != null) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                    child: const SizedBox.square(dimension: 8),
                  ),
                  const SizedBox(width: AppSpace.sm),
                ],
                Text(
                  label.toUpperCase(),
                  style: AppType.label.copyWith(color: selected ? AppColors.ink : AppColors.cream),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
