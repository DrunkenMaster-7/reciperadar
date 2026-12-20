import 'package:material_ui/material_ui.dart';

import '../../models/recipe.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';
import '../../utils/format.dart';
import '../common/diet_mark.dart';
import '../common/pressable.dart';
import 'recipe_image.dart';

/// One recipe in a grid: photo on top, name and details below.
///
/// Built to the Week 1 brief: its own widget file, rounded corners
/// (ClipRRect, inside Pressable) and a fixed image height.
/// Text sits below the photo, not on it, so it reads on every photo.
class RecipeCard extends StatelessWidget {
  static const double imageHeight = 168;
  static const double height = imageHeight + 112; // photo + text block (fits a two-line name)

  final Recipe recipe;
  final int number; // catalogue number, printed as № 01
  final VoidCallback? onTap;

  const RecipeCard({super.key, required this.recipe, required this.number, this.onTap});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Pressable(
      onTap: onTap,
      builder: (context, active) => ColoredBox(
        color: AppColors.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRect(child: RecipeImage(recipe: recipe, zoomed: active && !reduceMotion)),
                  Positioned(
                    top: AppSpace.sm,
                    left: AppSpace.sm,
                    child: _NumberTag(number: number, lit: active),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.title.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: [
                      DietMark(diet: recipe.diet, size: 12),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Text(
                          // On narrow phone cards, the category alone; the cuisine is on the detail page.
                          (MediaQuery.sizeOf(context).width < 520 ? recipe.category : '${recipe.category} / ${recipe.area}')
                              .toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.label.copyWith(color: AppColors.saffron),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small catalogue tag, like a label on a jar: № 01.
class _NumberTag extends StatelessWidget {
  final int number;
  final bool lit;

  const _NumberTag({required this.number, required this.lit});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xs),
      decoration: BoxDecoration(
        color: lit ? AppColors.saffron : AppColors.ink.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(AppSpace.xs),
      ),
      child: Text(
        '№ ${twoDigits(number)}',
        style: AppType.label.copyWith(color: lit ? AppColors.ink : AppColors.cream),
      ),
    );
  }
}
