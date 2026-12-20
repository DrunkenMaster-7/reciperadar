/// How a dish sits with dietary choices, using the convention Indian diners
/// know from food packaging: a green mark for veg, a brown mark for non-veg.
/// Dishes with egg carry the brown mark, as on packaging, but say
/// "contains egg" so people who eat eggs can still find them.
enum Diet {
  veg('Veg'),
  egg('Contains egg'),
  nonVeg('Non-veg');

  const Diet(this.label);

  final String label;

  /// Works the diet out from the category and ingredients, because the
  /// recipe data has no diet field of its own. When in doubt it errs towards
  /// non-veg: wrongly calling a dish veg would break a vegetarian's trust.
  static Diet of({required String category, required List<String> ingredients}) {
    if (_meatCategories.contains(category)) return Diet.nonVeg;
    final text = ingredients.join(' ').toLowerCase();
    if (_meatWords.hasMatch(text)) return Diet.nonVeg;
    if (_eggWords.hasMatch(text)) return Diet.egg;
    return Diet.veg;
  }

  /// The ingredient that decided the mark, e.g. "worcestershire".
  /// Shown on the detail page, so a surprising mark explains itself.
  static String? reasonFor({required List<String> ingredients}) {
    final text = ingredients.join(' ').toLowerCase();
    return _meatWords.firstMatch(text)?.group(0) ?? _eggWords.firstMatch(text)?.group(0);
  }
}

/// The three choices on the home screen's diet switch.
enum DietFilter {
  all('All'),
  veg('Veg'),
  nonVeg('Non-veg');

  const DietFilter(this.label);

  final String label;

  bool allows(Diet diet) => switch (this) {
        DietFilter.all => true,
        DietFilter.veg => diet == Diet.veg,
        DietFilter.nonVeg => diet != Diet.veg,
      };

  /// The mark shown next to the label, if any.
  Diet? get mark => switch (this) {
        DietFilter.all => null,
        DietFilter.veg => Diet.veg,
        DietFilter.nonVeg => Diet.nonVeg,
      };
}

const _meatCategories = {'Beef', 'Chicken', 'Goat', 'Lamb', 'Pork', 'Seafood'};

final _meatWords = RegExp(
  r'\b(chicken|beef|lamb|mutton|goat|pork|bacon|ham|sausages?|black pudding|'
  r'turkey|duck|fish|salmon|tuna|cod|prawns?|shrimps?|crab|squid|anchov\w*|'
  r'mussels?|clams?|chorizo|gelatine?|lard|worcestershire|oyster sauce)\b',
);

// "\b" stops "eggplant" from counting as egg. Meringue is made of egg white.
final _eggWords = RegExp(r'\b(eggs?|egg yolks?|meringue)\b');
