import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file. Loads the app's real fonts, because by
/// default tests draw every letter as a full square, which makes text far
/// wider than it really is and turns the layout checks into false alarms.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  const fonts = {
    'FrauncesDisplay': ['FrauncesDisplay-Regular.ttf', 'FrauncesDisplay-Italic.ttf'],
    'FrauncesText': ['FrauncesText-Regular.ttf', 'FrauncesText-SemiBold.ttf'],
    'PlexMono': ['IBMPlexMono-Regular.ttf', 'IBMPlexMono-Medium.ttf'],
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    for (final file in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }
  await testMain();
}
