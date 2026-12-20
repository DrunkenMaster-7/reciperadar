import 'package:flutter_test/flutter_test.dart';
import 'package:reciperadar/data/sample_recipes.dart';
import 'package:reciperadar/models/diet.dart';
import 'package:reciperadar/models/meal_time.dart';
import 'package:reciperadar/models/planet.dart';
import 'package:reciperadar/models/recipe.dart';

Recipe _recipe({
  String category = 'Dessert',
  List<String> ingredients = const [],
  String instructions = '',
}) {
  return Recipe(
    id: '1',
    name: 'Test',
    category: category,
    area: 'Indian',
    imageUrl: '',
    ingredients: ingredients,
    instructions: instructions,
  );
}

Recipe _sample(String name) => sampleRecipes.firstWhere((r) => r.name == name);

void main() {
  test('instructions are split into one step per sentence', () {
    final recipe = _recipe(instructions: 'Boil the milk. Add sugar. Stir well.');
    expect(recipe.steps, ['Boil the milk.', 'Add sugar.', 'Stir well.']);
  });

  group('diet', () {
    test('a meat category is non-veg', () {
      expect(_recipe(category: 'Chicken').diet, Diet.nonVeg);
    });
    test('eggs are flagged, eggplant is not', () {
      expect(_recipe(ingredients: ['Eggs, 2']).diet, Diet.egg);
      expect(_recipe(ingredients: ['Eggplant, 1']).diet, Diet.veg);
    });
    test('hidden anchovies: Yaki Udon is listed vegetarian but is non-veg', () {
      final udon = _sample('Yaki Udon');
      expect(udon.category, 'Vegetarian');
      expect(udon.diet, Diet.nonVeg);
      expect(udon.dietReason, 'worcestershire');
    });
    test('meringue counts as egg', () {
      expect(_sample('Eton Mess').diet, Diet.egg);
    });
    test('paneer is veg', () {
      expect(_sample('Matar Paneer').diet, Diet.veg);
    });
  });

  group('meal time', () {
    test('hours map to the right moment', () {
      expect(MealTime.forHour(8), MealTime.morning);
      expect(MealTime.forHour(13), MealTime.afternoon);
      expect(MealTime.forHour(19), MealTime.evening);
      expect(MealTime.forHour(23), MealTime.late);
      expect(MealTime.forHour(3), MealTime.late);
    });
    test('the Sun / Moon switch picks day or night food', () {
      expect(MealTime.forPart(night: false, hour: 8), MealTime.morning);
      expect(MealTime.forPart(night: false, hour: 21), MealTime.afternoon);
      expect(MealTime.forPart(night: true, hour: 9), MealTime.evening);
      expect(MealTime.forPart(night: true, hour: 23), MealTime.late);
    });
    test('breakfast leads in the morning, desserts late at night', () {
      expect(MealTime.morning.rank(sampleRecipes).first.group, 'Breakfast');
      expect(MealTime.late.rank(sampleRecipes).first.group, 'Desserts');
    });
  });

  group('planets', () {
    test('six cuisine planets, Indian first in the evening', () {
      final planets = Planet.build(recipes: sampleRecipes, lens: Lens.cuisine, mealTime: MealTime.evening);
      expect(planets.length, 6);
      expect(planets.first.name, 'Indian');
    });
    test('the device country moves its cuisine to the inner orbit', () {
      final planets = Planet.build(
        recipes: sampleRecipes,
        lens: Lens.cuisine,
        mealTime: MealTime.evening,
        homeCuisine: 'Thai',
      );
      expect(planets.first.name, 'Thai');
    });
    test('in the evening, chicken is the closest category', () {
      final planets = Planet.build(recipes: sampleRecipes, lens: Lens.category, mealTime: MealTime.evening);
      expect(planets.first.name, 'Chicken');
    });
  });
}
