import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reciperadar/data/sample_recipes.dart';
import 'package:reciperadar/models/cooking.dart';
import 'package:reciperadar/screens/app_shell.dart';
import 'package:reciperadar/services/cues.dart';
import 'package:reciperadar/theme/app_theme.dart';
import 'package:reciperadar/widgets/recipe/recipe_card.dart';

/// Cook mode, and every screen at four sizes.
///
/// Flutter fails a test when anything overflows its space (the yellow and
/// black stripe), so walking each screen at each size is an automatic
/// check that nothing is cut off or pushed over something else.

const _sizes = {
  'small phone 320x568': Size(320, 568),
  'phone 375x812': Size(375, 812),
  'tablet 768x1024': Size(768, 1024),
  'laptop 1366x768': Size(1366, 768),
};

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openApp(WidgetTester tester, Size size) async {
  Cues.soundOn.value = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const AppShell()));
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await _settle(tester);
}

Finder _card(String name) => find.ancestor(of: find.text(name), matching: find.byType(RecipeCard));

Future<void> _openDish(WidgetTester tester, String query, String name) async {
  await tester.enterText(find.byType(TextField), query);
  await _settle(tester);
  await _tap(tester, _card(name));
}

/// Opens a dish, then goes all the way through Cook mode to the end.
Future<void> _cookDalFry(WidgetTester tester) async {
  final dal = sampleRecipes.firstWhere((r) => r.name == 'Dal Fry');
  await _openDish(tester, 'dal', 'Dal Fry');
  await _tap(tester, find.text('Start cooking'));
  expect(find.textContaining('First, gather'), findsOneWidget);

  await _tap(tester, find.text('Toor dal'));
  expect(find.textContaining('01 OF 15 IN THE POT'), findsOneWidget);

  await _tap(tester, find.text('I HAVE EVERYTHING'));
  await _tap(tester, find.text('START COOKING'));
  expect(find.text('STEP 01 OF ${dal.steps.length.toString().padLeft(2, '0')}'), findsOneWidget);

  for (var i = 0; i < dal.steps.length - 1; i++) {
    await _tap(tester, find.text('NEXT STEP'));
  }
  expect(find.text('LAST STEP'), findsOneWidget);
  await _tap(tester, find.text('FINISH'));
  expect(find.textContaining('is ready.'), findsOneWidget);
}

void main() {
  group('timers found in steps', () {
    test('minutes, hours and seconds', () {
      expect(timerIn('Simmer for about 30 minutes, until soft.'), const Duration(minutes: 30));
      expect(timerIn('Marinate for 2 hours.'), const Duration(hours: 2));
      expect(timerIn('Stir for 30 seconds.'), const Duration(seconds: 30));
    });
    test('a range takes the short end, so you check early', () {
      expect(timerIn('Bake for 20 to 25 minutes.'), const Duration(minutes: 20));
      expect(timerIn('Fry for 2-4 minutes.'), const Duration(minutes: 2));
    });
    test('words count too', () {
      expect(timerIn('Soak it in water for an hour.'), const Duration(hours: 1));
      expect(timerIn('Stir for a minute.'), const Duration(minutes: 1));
    });
    test('no time, no timer', () {
      expect(timerIn('Serve with rice.'), isNull);
    });
    test('the clock reads like a kitchen timer', () {
      expect(clock(const Duration(minutes: 9, seconds: 5)), '9:05');
      expect(clock(const Duration(hours: 1, minutes: 30)), '1:30:00');
    });
  });

  group('cook log', () {
    final dal = sampleRecipes.first;
    test('remembers where you stopped, and clears it when you finish', () {
      final log = CookLog()..saveProgress(dal, 3);
      expect(log.stoppedAt(dal), 3);
      log.finish(dal);
      expect(log.stoppedAt(dal), isNull);
      expect(log.timesCooked(dal), 1);
    });
  });

  group('cook mode', () {
    testWidgets('gather, every step, then the finish', (tester) async {
      await _openApp(tester, const Size(1000, 1400));
      await _cookDalFry(tester);

      // Back on the recipe page, the bar remembers the dish was cooked.
      await _tap(tester, find.text('BACK TO RECIPE'));
      expect(find.textContaining('COOKED 1X'), findsOneWidget);
    });

    testWidgets('leaving midway offers to resume at that step', (tester) async {
      await _openApp(tester, const Size(1000, 1400));
      await _openDish(tester, 'dal', 'Dal Fry');
      await _tap(tester, find.text('Start cooking'));
      await _tap(tester, find.text('START (15 LEFT)'));
      await _tap(tester, find.text('NEXT STEP'));
      await _tap(tester, find.byTooltip('Leave cook mode'));

      expect(find.text('Resume at step 2'), findsOneWidget);
    });

    testWidgets('a step with a time has a timer that counts down', (tester) async {
      await _openApp(tester, const Size(1000, 1400));
      await _openDish(tester, 'dal', 'Dal Fry');
      await _tap(tester, find.text('Start cooking'));
      await _tap(tester, find.text('START (15 LEFT)'));
      // Dal Fry step 2: "Simmer it ... for about 30 minutes".
      await _tap(tester, find.text('NEXT STEP'));
      expect(find.text('30:00'), findsOneWidget);

      await _tap(tester, find.text('START TIMER'));
      await tester.pump(const Duration(seconds: 3));
      expect(find.textContaining('29:5'), findsWidgets);

      await _tap(tester, find.text('RESET'));
      expect(find.text('START TIMER'), findsOneWidget);
    });
  });

  group('no overflow at any size', () {
    for (final entry in _sizes.entries) {
      testWidgets('home, search, empty search, favourites: ${entry.key}', (tester) async {
        await _openApp(tester, entry.value);
        await tester.enterText(find.byType(TextField), 'curry');
        await _settle(tester);
        await tester.enterText(find.byType(TextField), 'zzzz');
        await _settle(tester);
        expect(find.text('No recipes found'), findsOneWidget);
        await tester.enterText(find.byType(TextField), '');
        await _settle(tester);
        await _tap(tester, find.text('FAVOURITES'));
        expect(find.text('Nothing saved yet'), findsOneWidget);
      });

      testWidgets('recipe page and every stage of cook mode: ${entry.key}', (tester) async {
        await _openApp(tester, entry.value);
        await _cookDalFry(tester);
      });
    }
  });
}
