import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography for RecipeRadar. Two families, each with one job:
///
/// - Fraunces, a warm old-style serif, is the voice of a printed cookbook.
///   A Display cut for big headlines, a Text cut for reading.
/// - IBM Plex Mono is the voice of the "radar": labels, counts and numbers.
///
/// Type scale (px): 12 label · 14 quantity · 17 body · 20 title · 24 section
/// · 32 step number · 40 / 64 / 88 display. Nothing else is used.
class AppType {
  AppType._();

  static const String display = 'FrauncesDisplay';
  static const String text = 'FrauncesText';
  static const String mono = 'PlexMono';

  /// Home headline size: big on laptops, compact on phones so the
  /// solar system keeps most of the screen.
  static double headlineSize({required bool isWide, required bool isTall}) =>
      isWide && isTall ? 88 : 40;

  /// Page titles (planet name, dish name).
  static double titleSize(bool isWide) => isWide ? 64 : 40;

  static const TextStyle headline = TextStyle(
    fontFamily: display,
    fontSize: 40,
    height: 1.0,
    letterSpacing: -1.0,
    color: AppColors.cream,
  );

  /// The italic, saffron voice. Headline second lines and step numbers.
  static const TextStyle headlineItalic = TextStyle(
    fontFamily: display,
    fontStyle: FontStyle.italic,
    fontSize: 40,
    height: 1.0,
    letterSpacing: -0.8,
    color: AppColors.saffron,
  );

  static const TextStyle title = TextStyle(
    fontFamily: text,
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 1.15,
    color: AppColors.cream,
  );

  static const TextStyle body = TextStyle(
    fontFamily: text,
    fontSize: 17,
    height: 1.6,
    color: AppColors.cream,
  );

  /// Small uppercase labels. 12px is the smallest size used anywhere.
  static const TextStyle label = TextStyle(
    fontFamily: mono,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    letterSpacing: 1.4,
    color: AppColors.muted,
  );

  static const TextStyle quantity = TextStyle(
    fontFamily: mono,
    fontSize: 14,
    color: AppColors.muted,
  );
}
