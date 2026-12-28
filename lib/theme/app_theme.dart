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
        // The Undo bar after removing a favourite: dark, with the saffron action.
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF2A231E),
          contentTextStyle: AppType.body.copyWith(fontSize: 15, height: 1.3),
          actionTextColor: AppColors.saffron,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: AppColors.hairline),
          ),
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.saffron,
          selectionColor: AppColors.saffron.withValues(alpha: 0.35),
          selectionHandleColor: AppColors.saffron,
        ),
      );
}
