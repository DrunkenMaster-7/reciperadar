import 'package:material_ui/material_ui.dart';

import '../models/diet.dart';
import '../models/favourites.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_type.dart';
import '../utils/format.dart';
import '../widgets/common/diet_mark.dart';
import '../widgets/common/favourite_button.dart';
import '../widgets/common/illustrations.dart';
import '../widgets/common/reveal.dart';
import '../widgets/common/round_button.dart';
import '../widgets/detail/ingredient_row.dart';
import '../widgets/detail/section_heading.dart';
import '../widgets/detail/stat_strip.dart';
import '../widgets/detail/step_row.dart';
import '../widgets/detail/tag_chip.dart';
import '../widgets/recipe/recipe_image.dart';

/// One recipe, read like a page from a cookbook.
/// The order follows how a cook thinks: what is it, what do I need, what do I do.
///
/// Week 2: opened with Navigator.push from any card, and the tapped Recipe
/// arrives through the constructor. The heart sits opposite the back
/// button, in the same 44px round style, so the two read as a pair.
class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;
  final int number; // catalogue number, printed as № 01
  final Favourites favourites;

  const RecipeDetailScreen({super.key, required this.recipe, required this.number, required this.favourites});

  /// Opens this screen with a soft fade, while the photo flies in from the card.
  static Route<void> route(Recipe recipe, int number, Favourites favourites) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 550),
      reverseTransitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) =>
          RecipeDetailScreen(recipe: recipe, number: number, favourites: favourites),
      transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= AppSpace.wideBreakpoint;
    final gutter = AppSpace.gutter(isWide);
    final steps = recipe.steps;
    final diet = recipe.diet;
    final listedAsVeg = recipe.category == 'Vegetarian' || recipe.category == 'Vegan';
    final reason = recipe.dietReason;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // The photo fills the top, then shrinks away as you scroll,
          // leaving the back button pinned.
          SliverAppBar(
            pinned: true,
            expandedHeight: isWide ? 520 : 360,
            backgroundColor: AppColors.ink,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leadingWidth: 72,
            leading: Padding(
              padding: const EdgeInsets.only(left: AppSpace.lg),
              child: Center(child: RoundButton.back(context)),
            ),
            actions: [
              FavouriteButton(recipe: recipe, favourites: favourites),
              const SizedBox(width: AppSpace.lg),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(recipe: recipe, announce: true),
                  const _PhotoShade(),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                // Keeps lines short enough to read comfortably on wide screens.
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpace.sm, gutter, AppSpace.huge),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Reveal(
                        child: Text(
                          '№ ${twoDigits(number)}',
                          style: AppType.label.copyWith(color: AppColors.saffron),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Reveal(
                        delay: const Duration(milliseconds: 80),
                        child: Text(
                          recipe.name,
                          style: AppType.headline.copyWith(fontSize: AppType.titleSize(isWide)),
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Reveal(
                        delay: const Duration(milliseconds: 120),
                        child: Wrap(
                          spacing: AppSpace.sm,
                          runSpacing: AppSpace.sm,
                          children: [
                            TagChip(label: recipe.category),
                            TagChip(label: recipe.area),
                            TagChip(
                              label: diet.label,
                              color: AppColors.cream,
                              leading: DietMark(diet: diet, size: 12),
                            ),
                          ],
                        ),
                      ),
                      // The API calls this dish vegetarian, but an ingredient says otherwise.
                      if (listedAsVeg && diet != Diet.veg && reason != null) ...[
                        const SizedBox(height: AppSpace.md),
                        Text(
                          'Listed as ${recipe.category.toLowerCase()}, but marked '
                          '${diet.label.toLowerCase()} here: it contains $reason.',
                          style: AppType.body.copyWith(color: AppColors.muted, fontSize: 15),
                        ),
                      ],
                      const SizedBox(height: AppSpace.xxl),
                      Reveal(
                        delay: const Duration(milliseconds: 160),
                        child: StatStrip(
                          stats: [
                            Stat(value: twoDigits(recipe.ingredients.length), label: 'Ingredients'),
                            Stat(value: twoDigits(steps.length), label: 'Steps'),
                            Stat(value: recipe.area, label: 'Cuisine'),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.xxxl),
                      const SectionHeading(number: '01', title: 'What you need', art: LadleArt()),
                      const SizedBox(height: AppSpace.sm),
                      for (final item in recipe.ingredients) IngredientRow(text: item),
                      const SizedBox(height: AppSpace.xxxl),
                      const SectionHeading(number: '02', title: 'How to make it', art: HandiArt(size: 40, steam: false)),
                      const SizedBox(height: AppSpace.xl),
                      for (var i = 0; i < steps.length; i++) StepRow(number: i + 1, text: steps[i]),
                      const SizedBox(height: AppSpace.xxl),
                      const Divider(height: 1, thickness: 1, color: AppColors.hairline),
                      const SizedBox(height: AppSpace.lg),
                      Text('RECIPE DATA  ·  THEMEALDB.COM', style: AppType.label),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Darkens the top of the photo for the back button,
/// and melts the bottom into the page.
class _PhotoShade extends StatelessWidget {
  const _PhotoShade();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.25, 0.65, 1.0],
          colors: [Color(0x9914110F), Color(0x0014110F), Color(0x0014110F), AppColors.ink],
        ),
      ),
    );
  }
}
