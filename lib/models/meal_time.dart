import 'recipe.dart';

/// The four moments of a day the app cooks for.
///
/// The clock on the user's device is the one thing we know about them
/// without asking. It decides the headline, the "pick" at the top,
/// and the order of every dish below it.
enum MealTime {
  morning(
    edition: 'Morning edition',
    pick: 'This morning’s pick',
    moment: 'the morning',
    lead: 'What’s for',
    twist: 'breakfast?',
    firstGroups: ['Breakfast', 'Desserts', 'Vegetarian', 'Starters'],
  ),
  afternoon(
    edition: 'Afternoon edition',
    pick: 'Today’s lunch pick',
    moment: 'lunchtime',
    lead: 'What’s for',
    twist: 'lunch today?',
    firstGroups: ['Vegetarian', 'Seafood', 'Pasta', 'Chicken', 'Starters'],
  ),
  evening(
    edition: 'Evening edition',
    pick: 'Tonight’s pick',
    moment: 'the evening',
    lead: 'What’s cooking',
    twist: 'tonight?',
    firstGroups: ['Chicken', 'Meat', 'Seafood', 'Vegetarian', 'Pasta'],
  ),
  late(
    edition: 'Late edition',
    pick: 'Late-night pick',
    moment: 'late night',
    lead: 'Still hungry',
    twist: 'at this hour?',
    firstGroups: ['Desserts', 'Starters', 'Vegetarian'],
  );

  const MealTime({
    required this.edition,
    required this.pick,
    required this.moment,
    required this.lead,
    required this.twist,
    required this.firstGroups,
  });

  final String edition; // top-right of the masthead
  final String pick; // label on the featured dish
  final String moment; // "sorted for the evening"
  final String lead; // upright half of the headline
  final String twist; // italic half of the headline
  final List<String> firstGroups; // most fitting food groups first

  static MealTime forHour(int hour) {
    if (hour >= 5 && hour < 11) return MealTime.morning;
    if (hour >= 11 && hour < 16) return MealTime.afternoon;
    if (hour >= 16 && hour < 22) return MealTime.evening;
    return MealTime.late;
  }

  static MealTime now() => forHour(DateTime.now().hour);

  bool get isNight => this == MealTime.evening || this == MealTime.late;

  /// The user's Sun / Moon switch. The clock still picks the closest
  /// moment within that half of the day.
  static MealTime forPart({required bool night, required int hour}) {
    if (night) return hour >= 22 || hour < 4 ? MealTime.late : MealTime.evening;
    return hour >= 4 && hour < 11 ? MealTime.morning : MealTime.afternoon;
  }

  /// Puts the best-fitting dishes for this moment first.
  /// Dishes that fit equally well keep their catalogue order.
  List<Recipe> rank(List<Recipe> recipes) {
    int fit(Recipe recipe) {
      final position = firstGroups.indexOf(recipe.group);
      return position == -1 ? firstGroups.length : position;
    }

    final ranked = List.of(recipes);
    ranked.sort((a, b) {
      final byFit = fit(a).compareTo(fit(b));
      if (byFit != 0) return byFit;
      return recipes.indexOf(a).compareTo(recipes.indexOf(b));
    });
    return ranked;
  }
}
