import 'package:material_ui/material_ui.dart';

import '../data/sample_recipes.dart';
import '../models/cooking.dart';
import '../models/favourites.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_type.dart';
import '../utils/format.dart';
import '../widgets/common/contained.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/masthead.dart';
import '../widgets/common/reveal.dart';
import '../widgets/recipe/recipe_grid.dart';
import 'recipe_detail_screen.dart';

/// The Favourites tab: a shelf of the dishes you kept, newest first.
///
/// It reads the same [Favourites] object as Home, handed down by AppShell,
/// so a dish saved anywhere appears here at once and a dish removed here
/// disappears at once (ListenableBuilder rebuilds the shelf on every change).
class FavouritesScreen extends StatelessWidget {
  final Favourites favourites;
  final CookLog cookLog;
  final VoidCallback onBrowse; // takes you back to the Home tab

  const FavouritesScreen({super.key, required this.favourites, required this.cookLog, required this.onBrowse});

  int _numberOf(Recipe recipe) => sampleRecipes.indexOf(recipe) + 1;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= AppSpace.wideBreakpoint;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: favourites,
          builder: (context, _) {
            final saved = favourites.savedFrom(sampleRecipes);
            final count = saved.length;

            return SingleChildScrollView(
              child: Contained(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Masthead(note: 'Your shelf'),
                    SizedBox(height: isWide ? AppSpace.huge : AppSpace.xxxl),
                    Reveal(
                      child: Text(
                        'SAVED  ·  ${twoDigits(count)} ${count == 1 ? 'DISH' : 'DISHES'}',
                        style: AppType.label.copyWith(color: AppColors.saffron),
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                    Reveal(
                      delay: const Duration(milliseconds: 80),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Favourites,\n'),
                            TextSpan(
                              text: 'kept for later.',
                              style: AppType.headlineItalic.copyWith(fontSize: AppType.titleSize(isWide)),
                            ),
                          ],
                        ),
                        style: AppType.headline.copyWith(fontSize: AppType.titleSize(isWide)),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    const Divider(height: 1, thickness: 1, color: AppColors.hairline),
                    const SizedBox(height: AppSpace.xl),
                    if (saved.isEmpty)
                      EmptyState(
                        title: 'Nothing saved yet',
                        message: 'Tap the heart on any dish and it will wait for you here.',
                        actions: [EmptyAction(label: 'Browse dishes', onTap: onBrowse)],
                      )
                    else
                      RecipeGrid(
                        recipes: saved,
                        numberOf: _numberOf,
                        favourites: favourites,
                        cookLog: cookLog,
                        shrinkWrap: true,
                        onOpen: (recipe) => Navigator.of(context).push(
                          RecipeDetailScreen.route(recipe, _numberOf(recipe), favourites, cookLog),
                        ),
                      ),
                    const SizedBox(height: AppSpace.huge),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
