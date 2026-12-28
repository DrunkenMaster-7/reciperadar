import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/sample_recipes.dart';
import '../models/cooking.dart';
import '../models/diet.dart';
import '../models/favourites.dart';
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
import '../widgets/common/empty_state.dart';
import '../widgets/common/illustrations.dart';
import '../widgets/common/masthead.dart';
import '../widgets/common/menu_card.dart';
import '../widgets/common/reveal.dart';
import '../widgets/common/search_field.dart';
import '../widgets/recipe/group_chips.dart';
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
///
/// Week 2:
/// - A search box at the top. Typing means you already know what you want,
///   so the solar system (made for browsing) steps aside and the matching
///   dishes take its place. Clearing the box brings the system back.
///   The box keeps the same place in both modes, so typing never makes
///   the page jump.
/// - Group chips above the grid (stretch goal), in "best for now" order.
/// - Hearts on every card. The favourites list itself lives in the parent
///   (AppShell) and is passed down here.
class HomeScreen extends StatefulWidget {
  final Favourites favourites;
  final CookLog cookLog;

  const HomeScreen({super.key, required this.favourites, required this.cookLog});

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

  // Search and chips (Week 2).
  final TextEditingController _searchText = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';
  String? _group; // null = every group

  bool get _searching => _query.trim().isNotEmpty;

  MealTime get _mealTime => MealTime.forPart(night: _night, hour: _hour);

  @override
  void dispose() {
    _searchText.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Catalogue number, fixed per dish however the list is sorted.
  int _numberOf(Recipe recipe) => sampleRecipes.indexOf(recipe) + 1;

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(RecipeDetailScreen.route(recipe, _numberOf(recipe), widget.favourites, widget.cookLog));
  }

  void _openPick(Recipe recipe) {
    Cues.tap();
    _openRecipe(recipe);
  }

  void _openPlanet(Planet planet) {
    Cues.enter();
    Navigator.of(context).push(
      PlanetScreen.route(
        planet: planet,
        numberOf: _numberOf,
        moment: _mealTime.moment,
        favourites: widget.favourites,
        cookLog: widget.cookLog,
      ),
    );
  }

  void _toggleNight() {
    Cues.enter();
    setState(() => _night = !_night);
  }

  void _onSearch(String text) => setState(() => _query = text);

  void _clearSearch() {
    Cues.back();
    _searchText.clear();
    setState(() => _query = '');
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

    // Chips: the groups on screen right now, in "best for now" order.
    // A chosen group that the diet switch has emptied quietly falls back to All.
    final groups = <String>[];
    for (final recipe in ranked) {
      if (!groups.contains(recipe.group)) groups.add(recipe.group);
    }
    final group = groups.contains(_group) ? _group : null;

    // What the grid shows: diet, then search (by name, cuisine or category), then chip.
    final shown = ranked
        .where((recipe) => recipe.matches(_query))
        .where((recipe) => group == null || recipe.group == group)
        .toList();

    final dishes = _Dishes(
      searching: _searching,
      query: _query.trim(),
      recipes: shown,
      moment: mealTime.moment,
      diet: _diet,
      groups: groups,
      group: group,
      favourites: widget.favourites,
      cookLog: widget.cookLog,
      numberOf: _numberOf,
      onOpen: _openRecipe,
      onGroup: (value) => setState(() => _group = value),
      onClearSearch: _clearSearch,
      onAllDiets: () => setState(() => _diet = DietFilter.all),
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
              // The masthead and the search box are always the first two
              // children, so the box keeps its focus when the mode changes.
              final top = [
                Contained(child: Masthead(note: mealTime.edition)),
                Contained(
                  child: SearchField(
                    controller: _searchText,
                    focusNode: _searchFocus,
                    onChanged: _onSearch,
                    onClear: _clearSearch,
                    total: sampleRecipes.length,
                  ),
                ),
              ];

              if (_searching) {
                return SingleChildScrollView(
                  child: Column(children: [...top, _ModeSwitch(searching: true, child: Contained(child: dishes))]),
                );
              }

              final header = _Header(
                mealTime: mealTime,
                pick: pick,
                lens: _lens,
                diet: _diet,
                big: side && constraints.maxHeight >= 900,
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
              return SingleChildScrollView(
                child: Column(
                  children: [
                    ...top,
                    _ModeSwitch(
                      searching: false,
                      child: Column(
                        children: [
                          if (side) _laptopHero(constraints, header, system) else system,
                          Contained(child: dishes),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Laptop: words on the left inside the content column, the sun resting
  /// on the right edge of the screen. The masthead and search sit above it.
  Widget _laptopHero(BoxConstraints c, Widget header, Widget system) {
    const topBlock = 132.0; // masthead + search box
    final heroHeight = math.max(c.maxHeight - topBlock, 680.0);
    const textWidth = 460.0;
    final systemLeft = Contained.leftEdge(c.maxWidth) + textWidth + AppSpace.xxxl;

    return SizedBox(
      height: heroHeight,
      child: Stack(
        children: [
          Positioned(left: systemLeft, top: AppSpace.lg, right: 0, bottom: AppSpace.xl, child: system),
          Contained(
            child: Align(
              alignment: Alignment.centerLeft,
              // On short laptop screens the menu card scales down a little
              // instead of spilling past the bottom of the hero.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(width: textWidth, child: header),
              ),
            ),
          ),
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

/// The handover between browsing (the solar system) and searching.
/// The old view fades out completely before the new one fades in, so the
/// two are never on screen together and nothing ever sits on top of text.
class _ModeSwitch extends StatelessWidget {
  final bool searching;
  final Widget child;

  const _ModeSwitch({required this.searching, required this.child});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 360),
      switchInCurve: const Interval(0.5, 1, curve: Curves.easeOutCubic),
      switchOutCurve: const Interval(0.5, 1, curve: Curves.easeInCubic),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(searching), child: child),
    );
  }
}

/// The grid under the system, and the results while searching.
/// Both are the same list, so they share one widget: a heading that says
/// what you are looking at, the chips, then the cards or an empty state.
class _Dishes extends StatelessWidget {
  final bool searching;
  final String query;
  final List<Recipe> recipes;
  final String moment;
  final DietFilter diet;
  final List<String> groups;
  final String? group;
  final Favourites favourites;
  final CookLog cookLog;
  final int Function(Recipe recipe) numberOf;
  final ValueChanged<Recipe> onOpen;
  final ValueChanged<String?> onGroup;
  final VoidCallback onClearSearch;
  final VoidCallback onAllDiets;

  const _Dishes({
    required this.searching,
    required this.query,
    required this.recipes,
    required this.moment,
    required this.diet,
    required this.groups,
    required this.group,
    required this.favourites,
    required this.cookLog,
    required this.numberOf,
    required this.onOpen,
    required this.onGroup,
    required this.onClearSearch,
    required this.onAllDiets,
  });

  @override
  Widget build(BuildContext context) {
    final count = recipes.length;
    final narrowing = [
      if (diet != DietFilter.all) '${diet.label} only',
      ?group,
    ];

    return Padding(
      padding: EdgeInsets.only(top: searching ? AppSpace.xxl : AppSpace.xxxl, bottom: AppSpace.huge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (searching)
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Looking for '),
                  TextSpan(text: '“$query”', style: AppType.headlineItalic.copyWith(fontSize: 40)),
                ],
              ),
              style: AppType.headline.copyWith(fontSize: 40, height: 1.1),
            )
          else
            Row(
              children: [
                Flexible(child: Text('Every dish', style: AppType.headline.copyWith(fontSize: 40))),
                const SizedBox(width: AppSpace.lg),
                const SpoonForkArt(size: 36),
              ],
            ),
          const SizedBox(height: AppSpace.sm),
          // Separate pieces, so a narrow screen breaks the line at a dot.
          Wrap(
            spacing: AppSpace.md,
            children: [
              Text('${twoDigits(count)} ${count == 1 ? 'DISH' : 'DISHES'}', style: AppType.label),
              for (final note in narrowing) Text('·  ${note.toUpperCase()}', style: AppType.label),
              if (count > 1) Text('·  BEST FOR ${moment.toUpperCase()} FIRST', style: AppType.label),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          GroupChips(groups: groups, selected: group, onChanged: onGroup),
          const SizedBox(height: AppSpace.lg),
          const Divider(height: 1, thickness: 1, color: AppColors.hairline),
          const SizedBox(height: AppSpace.xl),
          if (recipes.isEmpty)
            EmptyState(
              title: 'No recipes found',
              message: searching
                  ? 'Nothing on the radar for “$query”. Try a dish name, a cuisine like Indian, '
                      'or a category like Dessert.'
                  : 'No ${group?.toLowerCase() ?? ''} dishes with this diet choice yet.',
              actions: [
                if (searching) EmptyAction(label: 'Clear search', onTap: onClearSearch),
                if (diet != DietFilter.all) EmptyAction(label: 'Show all diets', onTap: onAllDiets),
                if (group != null) EmptyAction(label: 'Show every group', onTap: () => onGroup(null)),
              ],
            )
          else
            RecipeGrid(
              recipes: recipes,
              numberOf: numberOf,
              onOpen: onOpen,
              favourites: favourites,
              cookLog: cookLog,
              shrinkWrap: true,
            ),
        ],
      ),
    );
  }
}
