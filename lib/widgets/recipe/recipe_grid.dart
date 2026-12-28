import 'package:material_ui/material_ui.dart';

import '../../models/cooking.dart';
import '../../models/favourites.dart';
import '../../models/recipe.dart';
import '../../services/cues.dart';
import '../../theme/app_space.dart';
import '../common/reveal.dart';
import 'recipe_card.dart';

/// The recipe grid, used on the home screen and inside every planet.
/// GridView.builder only builds the cards that are actually on screen.
/// Columns: 2 on phones, 3 on tablets, 4 on laptops.
class RecipeGrid extends StatelessWidget {
  final List<Recipe> recipes;
  final int Function(Recipe recipe) numberOf;
  final ValueChanged<Recipe> onOpen;
  final Favourites? favourites; // shows a heart on every card when given
  final CookLog? cookLog; // shows a "cooked" stamp on dishes you have made
  final ScrollController? controller;
  final EdgeInsets padding;

  /// True when the grid sits inside a page that already scrolls.
  final bool shrinkWrap;

  const RecipeGrid({
    super.key,
    required this.recipes,
    required this.numberOf,
    required this.onOpen,
    this.favourites,
    this.cookLog,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        controller: controller,
        shrinkWrap: shrinkWrap,
        physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: AppSpace.gridColumns(constraints.maxWidth),
          mainAxisExtent: RecipeCard.height, // every card the same height
          crossAxisSpacing: AppSpace.gridGap(constraints.maxWidth),
          mainAxisSpacing: AppSpace.gridGap(constraints.maxWidth),
        ),
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          final recipe = recipes[index];
          return Reveal(
            key: ValueKey(recipe.id),
            delay: Duration(milliseconds: (index * 50).clamp(0, 500)),
            child: RecipeCard(
              recipe: recipe,
              number: numberOf(recipe),
              favourites: favourites,
              cookLog: cookLog,
              onTap: () {
                Cues.tap();
                onOpen(recipe);
              },
            ),
          );
        },
      ),
    );
  }
}
