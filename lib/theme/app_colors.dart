import 'package:material_ui/material_ui.dart';

/// Every colour in RecipeRadar. Change a value here and the whole app follows.
///
/// The interface is a kitchen at night: a warm near-black so food photos
/// glow, cream instead of pure white, and one saffron accent.
/// The planets get their own small set of traditional Indian pigment
/// colours, so each cuisine or category has a recognisable identity.
class AppColors {
  AppColors._();

  // Interface
  static const Color ink = Color(0xFF14110F); // page background (day)
  static const Color nightInk = Color(0xFF0E1016); // page background (night), a cooler black
  static const Color moonlight = Color(0xFFDCE3F0); // the moon
  static const Color surface = Color(0xFF1F1A16); // behind photos while loading
  static const Color hairline = Color(0xFF332B25); // thin rules and borders
  static const Color cream = Color(0xFFF3E9DC); // main text
  static const Color muted = Color(0xFFA89A8A); // labels, quantities
  static const Color saffron = Color(0xFFE8742A); // the one interface accent

  // Planet pigments
  static const Color turmeric = Color(0xFFE0A526);
  static const Color kumkum = Color(0xFFC2402A);
  static const Color indigo = Color(0xFF5B74C4);
  static const Color peacock = Color(0xFF2A9D8F);
  static const Color henna = Color(0xFF7E9A45);
  static const Color lotus = Color(0xFFD9718A);
  static const Color clay = Color(0xFFB8653A);

  static const List<Color> _pigments = [turmeric, kumkum, indigo, peacock, henna, lotus, clay];

  static const Map<String, Color> _planetColors = {
    'Indian': turmeric,
    'Italian': kumkum,
    'Japanese': lotus,
    'Thai': henna,
    'Mexican': clay,
    'British': indigo,
    'Vegetarian': henna,
    'Chicken': turmeric,
    'Meat': kumkum,
    'Seafood': indigo,
    'Pasta': clay,
    'Desserts': lotus,
    'Breakfast': peacock,
    'Starters': peacock,
  };

  /// A fixed colour per planet name, so a planet always looks the same.
  static Color forPlanet(String name) =>
      _planetColors[name] ?? _pigments[name.codeUnits.fold(0, (a, b) => a + b) % _pigments.length];
}
