import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';

/// One ingredient, set like a line on an old restaurant menu:
///
///   Flour . . . . . . . . . . . . 100 g
///
/// The dotted leader carries the eye from the name to its quantity.
class IngredientRow extends StatelessWidget {
  final String text; // "Flour, 100 g"

  const IngredientRow({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final split = text.lastIndexOf(', ');
    final name = split == -1 ? text : text.substring(0, split);
    final quantity = split == -1 ? '' : text.substring(split + 2);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
                child: Text(name, style: AppType.body),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    quantity.isEmpty ? '' : ' .' * 120,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: AppType.quantity.copyWith(
                      color: AppColors.muted.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // A long quantity ("1 tbsp chopped") wraps under itself instead of
              // pushing past the screen edge on narrow phones.
              // Name (60%) + quantity (30%) + gaps always fit inside the row.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.3),
                child: Text(quantity, textAlign: TextAlign.end, style: AppType.quantity),
              ),
            ],
          ),
        );
      },
    );
  }
}
