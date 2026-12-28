import 'package:material_ui/material_ui.dart';

import '../models/favourites.dart';
import '../services/cues.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';
import 'favourites_screen.dart';
import 'home_screen.dart';

/// The parent of the app: holds the bottom navigation and the favourites.
///
/// The brief asks for the favourites list to live in the widget that holds
/// the bottom bar, so both tabs see the same data. That is this widget:
/// it creates one [Favourites], hands it to both tabs, and disposes it.
///
/// - setState switches tabs.
/// - IndexedStack keeps both tabs alive, so Home keeps its scroll position
///   and your search when you visit Favourites and come back.
/// - HeroMode turns off the hidden tab's photo animations. Without it, a
///   dish that is on both tabs would have two photos with the same Hero tag,
///   and opening it would crash.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final Favourites _favourites = Favourites();
  int _tab = 0; // 0 = Home, 1 = Favourites

  @override
  void dispose() {
    _favourites.dispose();
    super.dispose();
  }

  void _goTo(int tab) {
    if (tab == _tab) return;
    Cues.tap();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeScreen(favourites: _favourites),
      FavouritesScreen(favourites: _favourites, onBrowse: () => _goTo(0)),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          for (var i = 0; i < tabs.length; i++) HeroMode(enabled: i == _tab, child: tabs[i]),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.hairline))),
        child: ListenableBuilder(
          listenable: _favourites,
          builder: (context, _) => BottomNavigationBar(
            currentIndex: _tab,
            onTap: _goTo,
            backgroundColor: AppColors.ink,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.saffron,
            unselectedItemColor: AppColors.muted,
            selectedLabelStyle: AppType.label.copyWith(letterSpacing: 1.6),
            unselectedLabelStyle: AppType.label.copyWith(letterSpacing: 1.6),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.radar),
                label: 'HOME',
                tooltip: 'Home',
              ),
              BottomNavigationBarItem(
                // The count shows the shelf is filling up, from any screen.
                icon: Badge(
                  isLabelVisible: _favourites.count > 0,
                  label: Text('${_favourites.count}'),
                  backgroundColor: AppColors.saffron,
                  textColor: AppColors.ink,
                  child: Icon(_tab == 1 ? Icons.favorite : Icons.favorite_border),
                ),
                label: 'FAVOURITES',
                tooltip: 'Favourites',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
