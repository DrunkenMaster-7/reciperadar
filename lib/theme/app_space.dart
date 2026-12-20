/// Spacing and layout rules, like the spacing tokens of a Figma file.
/// Every gap in the app comes from this scale (a 4-point grid), so the
/// rhythm stays consistent from screen to screen.
class AppSpace {
  AppSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double huge = 64;

  /// Screens wider than this get roomier spacing.
  static const double wideBreakpoint = 720;

  /// Screens wider than this put the sun on the right edge (laptop layout).
  /// Below it the solar system has no room beside the menu card, so
  /// tablets and small laptops get the stacked poster layout instead.
  static const double sideLayoutBreakpoint = 1280;

  /// Content never grows wider than this, so big screens keep real margins.
  static const double maxContent = 1200;

  /// Side padding of every screen.
  static double gutter(bool isWide) => isWide ? 48 : 20;

  /// Space between grid cards.
  static double gridGap(double width) => width >= wideBreakpoint ? 24 : 16;

  /// Corner radius of cards and photos (ClipRRect).
  static const double radius = 10;

  /// 2 columns on phones, 3 on tablets, 4 on laptops (Week 1 stretch goal).
  static int gridColumns(double width) {
    if (width >= 1000) return 4;
    if (width >= 640) return 3;
    return 2;
  }
}
