import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_type.dart';

/// The app-wide theme, built from the colour and type tokens.
class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.saffron,
          surface: AppColors.ink,
        ),
        scaffoldBackgroundColor: AppColors.ink,
        fontFamily: AppType.text,
      );
}
