import 'package:material_ui/material_ui.dart';

import '../models/cooking.dart';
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
import '../widgets/common/pressable.dart';
import '../widgets/common/reveal.dart';
import '../widgets/common/round_button.dart';
import '../widgets/detail/ingredient_row.dart';
import '../widgets/detail/section_heading.dart';
import '../widgets/detail/stat_strip.dart';
import '../widgets/detail/step_row.dart';
import '../widgets/detail/tag_chip.dart';
import '../widgets/recipe/recipe_image.dart';
import 'cook_screen.dart';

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
  final CookLog cookLog;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.number,
    required this.favourites,
    required this.cookLog,
  });

  /// Opens this screen with a soft fade, while the photo flies in from the card.
  static Route<void> route(Recipe recipe, int number, Favourites favourites, CookLog cookLog) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 550),
      reverseTransitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (context, animation, secondaryAnimation) =>
          RecipeDetailScreen(recipe: recipe, number: number, favourites: favourites, cookLog: cookLog),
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
      // Week 2 redesign: the way into Cook mode, always within thumb reach.
      bottomNavigationBar: _CookBar(
        recipe: recipe,
        cookLog: cookLog,
        onCook: () => Navigator.of(context).push(
          CookScreen.route(recipe: recipe, number: number, cookLog: cookLog, favourites: favourites),
        ),
      ),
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
                      for (var i = 0; i < recipe.ingredients.length; i++)
                        Reveal(
                          delay: Duration(milliseconds: (200 + i * 30).clamp(0, 650)),
                          child: IngredientRow(text: recipe.ingredients[i]),
                        ),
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

/// The bar under every recipe: how long the dish is, and one big way in.
/// If you left this dish halfway, it offers to pick up where you stopped.
class _CookBar extends StatelessWidget {
  final Recipe recipe;
  final CookLog cookLog;
  final VoidCallback onCook;

  const _CookBar({required this.recipe, required this.cookLog, required this.onCook});

  @override
  Widget build(BuildContext context) {
    final steps = recipe.steps;
    final timers = steps.where((step) => timerIn(step) != null).length;
    final narrow = MediaQuery.sizeOf(context).width < 400;
    final gutter = AppSpace.gutter(MediaQuery.sizeOf(context).width >= AppSpace.wideBreakpoint);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.ink,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: EdgeInsets.fromLTRB(gutter, AppSpace.md, gutter, AppSpace.md),
              child: ListenableBuilder(
                listenable: cookLog,
                builder: (context, _) {
                  final stopped = cookLog.stoppedAt(recipe);
                  final cooked = cookLog.timesCooked(recipe);
                  final title = stopped == null
                      ? 'Start cooking'
                      : stopped < 0
                          ? 'Resume gathering'
                          : 'Resume at step ${stopped + 1}';
                  final meta = [
                    '${twoDigits(steps.length)} STEPS',
                    if (timers > 0 && !narrow) '$timers ${timers == 1 ? 'TIMER' : 'TIMERS'}',
                    if (cooked > 0) 'COOKED ${cooked}X',
                  ].join('  ·  ');

                  return SizedBox(
                    height: 60,
                    child: Pressable(
                      onTap: onCook,
                      radius: AppSpace.sm,
                      builder: (context, active) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        color: active ? const Color(0xFFF08A45) : AppColors.saffron,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppType.title.copyWith(fontSize: 19, color: AppColors.ink),
                                  ),
                                  Text(
                                    meta,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppType.label.copyWith(color: AppColors.ink.withValues(alpha: 0.7)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpace.md),
                            AnimatedSlide(
                              offset: Offset(active ? 0.15 : 0, 0),
                              duration: const Duration(milliseconds: 200),
                              child: const Icon(Icons.arrow_forward, color: AppColors.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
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
