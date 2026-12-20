import 'meal_time.dart';
import 'recipe.dart';

/// What the planets stand for: where food comes from, or what kind it is.
enum Lens {
  cuisine('Cuisines', 'Cuisine'),
  category('Categories', 'Category');

  const Lens(this.label, this.singular);

  final String label;
  final String singular;
}

/// One planet: a named group of recipes.
class Planet {
  final String name;
  final Lens lens;
  final List<Recipe> recipes;

  const Planet({required this.name, required this.lens, required this.recipes});

  /// Used to pair the small planet on the home screen with the big one
  /// on the planet page, so it can fly between them.
  String get heroTag => 'planet-${lens.name}-$name';

  /// Groups recipes into planets and puts the most relevant first.
  /// The first planets go on the inner orbit, closest to the sun.
  ///
  /// - Cuisines: the user's own country first (read from the device),
  ///   then the cuisines with the most dishes that suit this moment.
  /// - Categories: what suits this time of day first.
  static List<Planet> build({
    required List<Recipe> recipes,
    required Lens lens,
    required MealTime mealTime,
    String? homeCuisine,
  }) {
    final groups = <String, List<Recipe>>{};
    for (final recipe in recipes) {
      final key = lens == Lens.cuisine ? recipe.area : recipe.group;
      groups.putIfAbsent(key, () => []).add(recipe);
    }

    final names = groups.keys.toList(); // in catalogue order

    // How many of a group's dishes are among the best fits for this moment.
    int fitCount(String name) => groups[name]!
        .where((recipe) => mealTime.firstGroups.take(2).contains(recipe.group))
        .length;

    int relevance(String name) {
      if (lens == Lens.cuisine) return name == homeCuisine ? -100 : -fitCount(name);
      final position = mealTime.firstGroups.indexOf(name);
      return position == -1 ? mealTime.firstGroups.length : position;
    }

    names.sort((a, b) {
      final byRelevance = relevance(a).compareTo(relevance(b));
      if (byRelevance != 0) return byRelevance;
      final bySize = groups[b]!.length.compareTo(groups[a]!.length);
      if (bySize != 0) return bySize;
      return recipes.indexWhere((r) => (lens == Lens.cuisine ? r.area : r.group) == a)
          .compareTo(recipes.indexWhere((r) => (lens == Lens.cuisine ? r.area : r.group) == b));
    });

    return [
      for (final name in names)
        Planet(name: name, lens: lens, recipes: mealTime.rank(groups[name]!)),
    ];
  }

  /// Maps the device's country to a cuisine we have, e.g. IN to Indian.
  static String? cuisineForCountry(String? countryCode) => switch (countryCode) {
        'IN' => 'Indian',
        'IT' => 'Italian',
        'JP' => 'Japanese',
        'TH' => 'Thai',
        'MX' => 'Mexican',
        'GB' => 'British',
        _ => null,
      };
}
