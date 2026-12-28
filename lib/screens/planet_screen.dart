import 'package:material_ui/material_ui.dart';

import '../models/cooking.dart';
import '../models/favourites.dart';
import '../models/planet.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_type.dart';
import '../utils/format.dart';
import '../widgets/common/reveal.dart';
import '../widgets/common/round_button.dart';
import '../widgets/recipe/recipe_grid.dart';
import '../widgets/solar/planet_body.dart';
import 'recipe_detail_screen.dart';

/// Inside a planet: every dish of one cuisine or category.
/// The small planet from the home screen flies in and grows into the
/// large one in the corner, so you feel you've travelled into it.
class PlanetScreen extends StatelessWidget {
  final Planet planet;
  final int Function(Recipe recipe) numberOf;
  final String moment; // "the evening", from the time of day
  final Favourites favourites;
  final CookLog cookLog;

  const PlanetScreen({
    super.key,
    required this.planet,
    required this.numberOf,
    required this.moment,
    required this.favourites,
    required this.cookLog,
  });

  static Route<void> route({
    required Planet planet,
    required int Function(Recipe recipe) numberOf,
    required String moment,
    required Favourites favourites,
    required CookLog cookLog,
  }) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 700),
      reverseTransitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) =>
          PlanetScreen(planet: planet, numberOf: numberOf, moment: moment, favourites: favourites, cookLog: cookLog),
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
    final planetSize = isWide ? 440.0 : 260.0;
    final count = planet.recipes.length;

    return Scaffold(
      body: Stack(
        children: [
          // The planet, large and partly off screen, behind everything.
          Positioned(
            top: -planetSize * 0.22,
            right: -planetSize * 0.28,
            child: Hero(tag: planet.heroTag, child: PlanetBody(name: planet.name, size: planetSize)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(gutter, AppSpace.lg, gutter, AppSpace.huge),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RoundButton.back(context),
                      // On phones the big planet reaches into the title area,
                      // so the title starts just below the planet's edge.
                      SizedBox(height: isWide ? 200 : planetSize * 0.78 - 44),
                      Reveal(
                        child: Text(
                          '${planet.lens.singular.toUpperCase()}  ·  ${twoDigits(count)} '
                          '${count == 1 ? 'DISH' : 'DISHES'}',
                          style: AppType.label.copyWith(color: AppColors.saffron),
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Reveal(
                        delay: const Duration(milliseconds: 80),
                        child: Text(
                          planet.name,
                          style: AppType.headline.copyWith(fontSize: AppType.titleSize(isWide)),
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Reveal(
                        delay: const Duration(milliseconds: 120),
                        child: Text(
                          'Best for $moment first.',
                          style: AppType.body.copyWith(color: AppColors.muted),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xxl),
                      RecipeGrid(
                        recipes: planet.recipes,
                        numberOf: numberOf,
                        shrinkWrap: true,
                        favourites: favourites,
                        cookLog: cookLog,
                        onOpen: (recipe) => Navigator.of(context).push(
                          RecipeDetailScreen.route(recipe, numberOf(recipe), favourites, cookLog),
                        ),
                      ),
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
