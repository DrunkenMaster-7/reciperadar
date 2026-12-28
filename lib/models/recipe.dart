import 'diet.dart';
import 'food_group.dart';

/// One recipe. Screens never hold recipe info themselves, they read it from here.
class Recipe {
  final String id; // unique, so favourites can tell recipes apart
  final String name;
  final String category; // e.g. Dessert
  final String area; // where the dish comes from, e.g. India
  final String imageUrl;
  final List<String> ingredients; // "Name, quantity", one per item
  final String instructions; // one block of text, as the API sends it

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.imageUrl,
    required this.ingredients,
    required this.instructions,
  });

  /// Veg, contains egg, or non-veg, worked out from the data.
  Diet get diet => Diet.of(category: category, ingredients: ingredients);

  /// The ingredient behind a non-veg or egg mark, if any.
  String? get dietReason => Diet.reasonFor(ingredients: ingredients);

  /// Which "Categories" planet this dish belongs to.
  String get group => foodGroupOf(category);

  /// Search: true when the query appears in the dish name, its cuisine or
  /// its category, ignoring capitals. "paneer", "Thai" and "dessert" all work.
  /// An empty query matches everything, so clearing the box shows every dish.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        area.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        group.toLowerCase().contains(q);
  }

  /// The instructions split into one step per sentence.
  /// A numbered list is easier to follow mid-cooking than one long paragraph.
  List<String> get steps => instructions
      .split('. ')
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .map((sentence) => sentence.endsWith('.') ? sentence : '$sentence.')
      .toList();
}
