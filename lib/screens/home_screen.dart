import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/sample_recipes.dart';
import '../models/diet.dart';
import '../models/meal_time.dart';
import '../models/planet.dart';
import '../models/recipe.dart';
import '../services/cues.dart';
import '../theme/app_colors.dart';
import '../theme/app_space.dart';
import '../theme/app_type.dart';
import '../utils/format.dart';
import '../widgets/common/choice_switch.dart';
import '../widgets/common/contained.dart';
import '../widgets/common/diet_mark.dart';
import '../widgets/common/illustrations.dart';
import '../widgets/common/menu_card.dart';
import '../widgets/common/radar_mark.dart';
import '../widgets/common/reveal.dart';
import '../widgets/common/round_button.dart';
import '../widgets/recipe/recipe_grid.dart';
import '../widgets/solar/solar_system.dart';
import 'planet_screen.dart';
import 'recipe_detail_screen.dart';

/// Home: a solar system of food that arranges itself around the user.
///
/// - The Sun / Moon decides day or night food. It starts from the clock,
///   and tapping it switches. The best planets sit on the closest orbits.
/// - The device's country brings its own cuisine to the inner orbit.
/// - Two switches: what the planets stand for, and what the user eats.
/// - Below the system, every dish in a plain grid (GridView.builder),
///   for people who would rather scan than explore.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final int _hour = DateTime.now().hour;
  final String? _homeCuisine = Planet.cuisineForCountry(
    WidgetsBinding.instance.platformDispatcher.locale.countryCode,
  );
  late bool _night = MealTime.forHour(_hour).isNight;
  Lens _lens = Lens.cuisine;
  DietFilter _diet = DietFilter.all;

  MealTime get _mealTime => MealTime.forPart(night: _night, hour: _hour);

  /// Catalogue number, fixed per dish however the list is sorted.
  int _numberOf(Recipe recipe) => sampleRecipes.indexOf(recipe) + 1;

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(RecipeDetailScreen.route(recipe, _numberOf(recipe)));
  }

  void _openPick(Recipe recipe) {
    Cues.tap();
    _openRecipe(recipe);
  }

  void _openPlanet(Planet planet) {
    Cues.enter();
    Navigator.of(context).push(
      PlanetScreen.route(planet: planet, numberOf: _numberOf, moment: _mealTime.moment),
    );
  }

  void _toggleNight() {
    Cues.enter();
    setState(() => _night = !_night);
  }

  @override
  Widget build(BuildContext context) {
    final mealTime = _mealTime;
    final visible = sampleRecipes.where((recipe) => _diet.allows(recipe.diet)).toList();
    final ranked = mealTime.rank(visible);
    final pick = ranked.isEmpty ? null : ranked.first;
    final planets = Planet.build(
      recipes: visible,
      lens: _lens,
      mealTime: mealTime,
      homeCuisine: _homeCuisine,
    );

    // Night shifts the whole page to a cooler black.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
      color: _night ? AppColors.nightInk : AppColors.ink,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final side = constraints.maxWidth >= AppSpace.sideLayoutBreakpoint;
              final header = _Header(
                mealTime: mealTime,
                pick: pick,
                lens: _lens,
                diet: _diet,
                big: side && constraints.maxHeight >= 760,
                centered: !side,
                onPick: _openPick,
                onLens: (lens) => setState(() => _lens = lens),
                onDiet: (diet) => setState(() => _diet = diet),
              );
              final system = SolarSystem(
                planets: planets,
                night: _night,
                onToggleNight: _toggleNight,
                onPlanetTap: _openPlanet,
                anchorRight: side,
                nearLabel: planets.isEmpty ? 'Nothing on the radar for this choice' : 'Best for ${mealTime.moment}',
                farLabel: 'Further out',
                header: side ? null : header, // on phones the header sits inside the system
              );
              final grid = _AllDishes(
                recipes: ranked,
                moment: mealTime.moment,
                numberOf: _numberOf,
                onOpen: _openRecipe,
              );
              return side
                  ? _laptopLayout(constraints, header, system, grid)
                  : _phoneLayout(system, grid);
            },
          ),
        ),
      ),
    );
  }

  /// Phone and tablet: one long poster. The Sun / Moon and the header live
  /// inside the system; planets continue down the page; every dish follows.
  Widget _phoneLayout(Widget system, Widget grid) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Contained(child: _Masthead(edition: _mealTime.edition)),
          system,
          Contained(child: grid),
        ],
      ),
    );
  }

  /// Laptop: words on the left inside the content column, the sun resting
  /// on the right edge of the screen, every dish below.
  Widget _laptopLayout(BoxConstraints c, Widget header, Widget system, Widget grid) {
    final heroHeight = math.max(c.maxHeight, 680.0);
    final textWidth = 460.0;
    final systemLeft = Contained.leftEdge(c.maxWidth) + textWidth + AppSpace.xxxl;

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: heroHeight,
            child: Stack(
              children: [
                Positioned(left: systemLeft, top: 88, right: 0, bottom: AppSpace.xl, child: system),
                Contained(
                  child: Column(
                    children: [
                      _Masthead(edition: _mealTime.edition),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(width: textWidth, child: header),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Contained(child: grid),
        ],
      ),
    );
  }
}

/// Brand on the left; today's edition and the sound switch on the right.
class _Masthead extends StatelessWidget {
  final String edition;

  const _Masthead({required this.edition});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: Row(
        children: [
          const RadarMark(size: 24),
          const SizedBox(width: AppSpace.md),
          Text('RECIPERADAR', style: AppType.label.copyWith(color: AppColors.cream, letterSpacing: 3)),
          const Spacer(),
          // On the narrowest phones the edition would push the sound switch
          // off screen; the menu card already says which menu this is.
          if (MediaQuery.sizeOf(context).width >= 400) ...[
            Text(edition.toUpperCase(), style: AppType.label),
            const SizedBox(width: AppSpace.lg),
          ],
          const SoundToggle(),
        ],
      ),
    );
  }
}

/// Headline, the pick of the moment, and the two switches.
class _Header extends StatelessWidget {
  final MealTime mealTime;
  final Recipe? pick;
  final Lens lens;
  final DietFilter diet;
  final bool big;
  final bool centered; // phones: a centred poster layout
  final ValueChanged<Recipe> onPick;
  final ValueChanged<Lens> onLens;
  final ValueChanged<DietFilter> onDiet;

  const _Header({
    required this.mealTime,
    required this.pick,
    required this.lens,
    required this.diet,
    required this.big,
    required this.centered,
    required this.onPick,
    required this.onLens,
    required this.onDiet,
  });

  @override
  Widget build(BuildContext context) {
    final size = big ? 88.0 : 44.0;
    final pick = this.pick;
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return MenuCard(
      child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        MenuDivider(label: mealTime.isNight ? "Tonight's menu" : "Today's menu"),
        const SizedBox(height: AppSpace.xl),
        Reveal(
          key: ValueKey(mealTime),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${mealTime.lead}\n', style: AppType.headline.copyWith(fontSize: size)),
                TextSpan(text: mealTime.twist, style: AppType.headlineItalic.copyWith(fontSize: size)),
              ],
            ),
            textAlign: textAlign,
            semanticsLabel: '${mealTime.lead} ${mealTime.twist}',
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        const MenuDivider(),
        if (pick != null) ...[
          const SizedBox(height: AppSpace.lg),
          _PickLine(label: mealTime.pick, recipe: pick, centered: centered, onTap: () => onPick(pick)),
        ],
        const SizedBox(height: AppSpace.lg),
        Wrap(
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [
            ChoiceSwitch<Lens>(
              value: lens,
              onChanged: onLens,
              options: [for (final option in Lens.values) ChoiceOption(value: option, label: option.label)],
            ),
            ChoiceSwitch<DietFilter>(
              value: diet,
              onChanged: onDiet,
              options: [
                for (final option in DietFilter.values)
                  ChoiceOption(
                    value: option,
                    label: option.label,
                    leading: option.mark == null ? null : DietMark(diet: option.mark!, size: 12),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xl),
        Text(
          centered ? 'TAP A PLANET BELOW\nTO STEP INSIDE' : 'TAP A PLANET TO STEP INSIDE\nSCROLL DOWN FOR EVERY DISH',
          textAlign: textAlign,
          style: AppType.label,
        ),
      ],
      ),
    );
  }
}

/// The single best dish for this moment, one tap away.
/// The label sits above the name, so long names wrap instead of being cut.
class _PickLine extends StatelessWidget {
  final String label;
  final Recipe recipe;
  final bool centered;
  final VoidCallback onTap;

  const _PickLine({required this.label, required this.recipe, required this.centered, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpace.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
        child: Column(
          crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: AppType.label.copyWith(color: AppColors.saffron)),
            const SizedBox(height: AppSpace.xs),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: recipe.name),
                  const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: EdgeInsets.only(left: AppSpace.sm),
                      child: Icon(Icons.arrow_forward, size: 18, color: AppColors.cream),
                    ),
                  ),
                ],
              ),
              textAlign: centered ? TextAlign.center : TextAlign.start,
              style: AppType.title.copyWith(fontSize: 22),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every dish, ranked for the moment, in a plain grid.
class _AllDishes extends StatelessWidget {
  final List<Recipe> recipes;
  final String moment;
  final int Function(Recipe recipe) numberOf;
  final ValueChanged<Recipe> onOpen;

  const _AllDishes({required this.recipes, required this.moment, required this.numberOf, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxxl, bottom: AppSpace.huge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Every dish', style: AppType.headline.copyWith(fontSize: 40)),
              const SizedBox(width: AppSpace.lg),
              const SpoonForkArt(size: 36),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          // Two pieces, so a narrow screen breaks the line at the dot.
          Wrap(
            spacing: AppSpace.md,
            children: [
              Text('${twoDigits(recipes.length)} DISHES  ·', style: AppType.label),
              Text('BEST FOR ${moment.toUpperCase()} FIRST', style: AppType.label),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          const Divider(height: 1, thickness: 1, color: AppColors.hairline),
          const SizedBox(height: AppSpace.xl),
          RecipeGrid(recipes: recipes, numberOf: numberOf, onOpen: onOpen, shrinkWrap: true),
        ],
      ),
    );
  }
}
