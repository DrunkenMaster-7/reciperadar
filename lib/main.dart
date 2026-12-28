import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

void main() => runApp(const RecipeRadarApp());

class RecipeRadarApp extends StatelessWidget {
  const RecipeRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RecipeRadar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AppShell(), // the parent that holds the tabs and favourites
    );
  }
}
