import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reciperadar/data/sample_recipes.dart';
import 'package:reciperadar/models/favourites.dart';
import 'package:reciperadar/screens/app_shell.dart';
import 'package:reciperadar/services/cues.dart';
import 'package:reciperadar/theme/app_theme.dart';
import 'package:reciperadar/widgets/recipe/recipe_card.dart';

/// Week 2 "Done when" checks, one test each, plus the logic underneath.
///
/// The app has animations that loop forever (the radar sweep, the steam),
/// so these tests move the clock forward by a fixed time instead of
/// waiting for everything to settle.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openApp(WidgetTester tester) async {
  Cues.soundOn.value = false;
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const AppShell()));
  await _settle(tester);
}

Future<void> _search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await _settle(tester);
}

/// The card's touch layer sits on top of its text, so tap the card itself.
Finder _card(String name) => find.ancestor(of: find.text(name), matching: find.byType(RecipeCard));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

void main() {
  group('search logic', () {
    final padThai = sampleRecipes.firstWhere((r) => r.name == 'Pad Thai');

    test('matches the name, ignoring capitals', () {
      expect(padThai.matches('pad'), isTrue);
      expect(padThai.matches('PAD THAI'), isTrue);
    });
    test('matches the cuisine and category too', () {
      expect(padThai.matches('thai'), isTrue);
      expect(sampleRecipes.where((r) => r.matches('dessert')), isNotEmpty);
    });
    test('an empty query matches every dish', () {
      expect(sampleRecipes.where((r) => r.matches('   ')).length, sampleRecipes.length);
    });
    test('nonsense matches nothing', () {
      expect(sampleRecipes.where((r) => r.matches('zzzz')), isEmpty);
    });
  });

  group('favourites logic', () {
    final a = sampleRecipes[0];
    final b = sampleRecipes[1];

    test('toggle saves, toggling again removes', () {
      final favourites = Favourites();
      expect(favourites.toggle(a), isTrue);
      expect(favourites.contains(a), isTrue);
      expect(favourites.toggle(a), isFalse);
      expect(favourites.contains(a), isFalse);
    });
    test('newest first, and undo puts a dish back in its place', () {
      final favourites = Favourites()
        ..toggle(a)
        ..toggle(b);
      expect(favourites.savedFrom(sampleRecipes), [b, a]);
      final position = favourites.positionOf(a);
      favourites.toggle(a);
      favourites.restore(a, position);
      expect(favourites.savedFrom(sampleRecipes), [b, a]);
    });
  });

  group('Week 2 done when', () {
    testWidgets('tapping a card opens that recipe', (tester) async {
      await _openApp(tester);
      await _search(tester, 'pad thai');
      await _tap(tester, _card('Pad Thai'));

      expect(find.text('What you need'), findsOneWidget);
      expect(find.text('Pad Thai'), findsWidgets);
      expect(find.text('Eton Mess'), findsNothing);
    });

    testWidgets('search filters as you type, clearing shows every dish', (tester) async {
      await _openApp(tester);
      expect(find.text('Every dish'), findsOneWidget);

      await _search(tester, 'CURRY');
      expect(find.text('Thai Green Curry'), findsOneWidget);
      expect(find.text('Eton Mess'), findsNothing);
      expect(find.text('Every dish'), findsNothing);

      await _tap(tester, find.byTooltip('Clear search'));
      expect(find.text('Every dish'), findsOneWidget);
      expect(find.textContaining('${sampleRecipes.length} DISHES'), findsWidgets);
    });

    testWidgets('a search with no matches says so and offers a way out', (tester) async {
      await _openApp(tester);
      await _search(tester, 'zzzz');
      expect(find.text('No recipes found'), findsOneWidget);

      await _tap(tester, find.text('CLEAR SEARCH'));
      expect(find.text('No recipes found'), findsNothing);
      expect(find.text('Every dish'), findsOneWidget);
    });

    testWidgets('favouriting shows on the Favourites tab, unfavouriting removes it', (tester) async {
      await _openApp(tester);
      await _search(tester, 'eton');
      await _tap(tester, find.byTooltip('Save to favourites'));

      await _tap(tester, find.text('FAVOURITES'));
      expect(find.text('Eton Mess'), findsOneWidget);
      expect(find.text('Nothing saved yet'), findsNothing);

      await _tap(tester, find.byTooltip('Remove from favourites'));
      expect(find.text('Eton Mess'), findsNothing);
      expect(find.text('Nothing saved yet'), findsOneWidget);
    });

    testWidgets('the heart on the recipe page reaches the Favourites tab', (tester) async {
      await _openApp(tester);
      await _search(tester, 'dal');
      await _tap(tester, _card('Dal Fry'));

      // The recipe page's heart is in the app bar.
      await _tap(tester, find.byTooltip('Save to favourites').last);
      await _tap(tester, find.byTooltip('Back'));

      await _tap(tester, find.text('FAVOURITES'));
      expect(find.text('Dal Fry'), findsOneWidget);
    });

    testWidgets('group chips narrow the grid (stretch goal)', (tester) async {
      await _openApp(tester);
      await _tap(tester, find.text('DESSERTS'));
      expect(find.text('Eton Mess'), findsOneWidget);
      expect(find.text('Pad Thai'), findsNothing);
    });
  });
}
