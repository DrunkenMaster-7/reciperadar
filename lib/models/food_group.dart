/// The planets of the "Categories" view.
///
/// The recipe API has 14 categories, and several hold only a dish or two,
/// which would make lonely, tiny planets. These groups merge them into the
/// choices people actually make: something with meat, something sweet.
String foodGroupOf(String category) => switch (category) {
      'Vegetarian' || 'Vegan' => 'Vegetarian',
      'Chicken' => 'Chicken',
      'Beef' || 'Lamb' || 'Pork' || 'Goat' => 'Meat',
      'Seafood' => 'Seafood',
      'Pasta' => 'Pasta',
      'Dessert' => 'Desserts',
      'Breakfast' => 'Breakfast',
      'Starter' || 'Side' => 'Starters',
      _ => 'More dishes',
    };
