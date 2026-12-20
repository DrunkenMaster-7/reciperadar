import 'package:material_ui/material_ui.dart';

import '../../services/cues.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';

/// One choice in a [ChoiceSwitch].
class ChoiceOption<T> {
  final T value;
  final String label;
  final Widget? leading; // e.g. the veg mark

  const ChoiceOption({required this.value, required this.label, this.leading});
}

/// A segmented switch: a row of options where exactly one is selected.
/// Used for Cuisines / Categories and All / Veg / Non-veg.
/// The selected option is filled cream, so the current state is
/// readable at a glance (visibility of system status).
class ChoiceSwitch<T> extends StatelessWidget {
  final List<ChoiceOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  const ChoiceSwitch({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // On the narrowest phones the switch scales down instead of overflowing.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: _frame(),
    );
  }

  Widget _frame() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(AppSpace.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            _Segment(
              option: option,
              selected: option.value == value,
              onTap: () {
                if (option.value == value) return;
                Cues.toggle();
                onChanged(option.value);
              },
            ),
        ],
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  final ChoiceOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({required this.option, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final leading = option.leading;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.cream : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpace.xs + 2),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.xs + 2),
          child: Padding(
            // 12 + 12 padding + text gives a 44px tall touch target.
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading, const SizedBox(width: AppSpace.sm)],
                Text(
                  option.label.toUpperCase(),
                  style: AppType.label.copyWith(
                    color: selected ? AppColors.ink : AppColors.cream,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
