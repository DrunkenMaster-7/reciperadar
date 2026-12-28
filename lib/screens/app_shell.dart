import 'package:material_ui/material_ui.dart';

import '../models/cooking.dart';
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

/// Eases a tab in when it is chosen: a short fade and a lift of a few
/// pixels, so switching tabs feels like turning to another page of the
/// same book rather than a hard cut. The tab's own state is untouched.
class _TabEnter extends StatefulWidget {
  final bool active;
  final Widget child;

  const _TabEnter({required this.active, required this.child});

  @override
  State<_TabEnter> createState() => _TabEnterState();
}

class _TabEnterState extends State<_TabEnter> with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic);

  @override
  void didUpdateWidget(_TabEnter old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _enter.value = 1;
      } else {
        _enter.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

class _AppShellState extends State<AppShell> {
  final Favourites _favourites = Favourites();
  final CookLog _cookLog = CookLog(); // what you've cooked and where you stopped
  int _tab = 0; // 0 = Home, 1 = Favourites

  @override
  void dispose() {
    _favourites.dispose();
    _cookLog.dispose();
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
      HomeScreen(favourites: _favourites, cookLog: _cookLog),
      FavouritesScreen(favourites: _favourites, cookLog: _cookLog, onBrowse: () => _goTo(0)),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          for (var i = 0; i < tabs.length; i++)
            HeroMode(enabled: i == _tab, child: _TabEnter(active: i == _tab, child: tabs[i])),
        ],
      ),
      // The bar's colour runs edge to edge, but its two tabs stay together in
      // a 480px column, so on a wide screen they aren't a long mouse trip apart.
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.ink,
          border: Border(top: BorderSide(color: AppColors.hairline)),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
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
        ),
      ),
    );
  }
}
