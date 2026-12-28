import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';

/// The search box at the top of Home.
///
/// Drawn like a line on a printed form rather than a rounded pill: one
/// hairline underneath that turns saffron while you type, the serif voice
/// for what you type, the mono voice for the hint.
/// The parent owns the text (controller) and the filtering (onChanged
/// then setState), so this widget only draws and reports.
class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final int total; // how many dishes there are to search, shown in the hint

  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 400;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          cursorColor: AppColors.saffron,
          style: AppType.title.copyWith(fontSize: 20, fontWeight: FontWeight.w400),
          decoration: InputDecoration(
            isDense: true,
            hintText: narrow ? 'Find a dish or cuisine' : 'Find a dish, a cuisine or a category',
            hintStyle: AppType.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w400,
              fontStyle: FontStyle.italic,
              color: AppColors.muted,
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(right: AppSpace.md),
              child: Icon(Icons.search, size: 22, color: AppColors.muted),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 44),
            // The clear button only exists while there is something to clear.
            // On narrow phones the count is dropped so the hint never gets cut.
            suffixIcon: value.text.isEmpty
                ? narrow
                    ? null
                    : Padding(
                    padding: const EdgeInsets.only(left: AppSpace.sm),
                    child: Text('$total DISHES', style: AppType.label),
                  )
                : IconButton(
                    onPressed: onClear,
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close, size: 20, color: AppColors.cream),
                  ),
            suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.md),
            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.hairline)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.saffron, width: 1.5)),
          ),
        ),
      ),
    );
  }
}
