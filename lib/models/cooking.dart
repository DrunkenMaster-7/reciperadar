import 'package:flutter/foundation.dart';

import 'recipe.dart';

/// Finds a timer in a step's text: "simmer for 30 minutes" gives 30 minutes.
///
/// A range like "10 to 15 minutes" gives the short end, so the cook checks
/// early instead of burning the dish. "an hour" and "a minute" count too.
/// Steps without a time get no timer, rather than a guessed one.
Duration? timerIn(String step) {
  final match = _timePattern.firstMatch(step.toLowerCase());
  if (match == null) return null;
  final amount = int.tryParse(match.group(1)!) ?? _wordNumbers[match.group(1)!];
  if (amount == null || amount == 0) return null;
  final unit = match.group(2)!;
  if (unit.startsWith('h')) return Duration(hours: amount);
  if (unit.startsWith('s')) return Duration(seconds: amount);
  return Duration(minutes: amount);
}

const _wordNumbers = {'a': 1, 'an': 1, 'one': 1, 'two': 2, 'three': 3, 'five': 5, 'ten': 10};

final _timePattern = RegExp(
  r'\b(\d+|an?|one|two|three|five|ten)(?:\s*(?:-|to)\s*\d+)?\s*'
  r'(hours?|hrs?|minutes?|mins?|seconds?|secs?)\b',
);

/// Shows a duration the way a kitchen timer does: 9:05, or 1:30:00.
String clock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// What the user has cooked, and where they stopped.
///
/// Owned by AppShell next to the favourites. It remembers the step you left
/// a dish at, so the recipe page can offer "Resume at step 4": an
/// unfinished task stays on people's minds, and making it one tap to
/// continue turns that pull into finishing the dish.
class CookLog extends ChangeNotifier {
  final Map<String, int> _times = {};
  final Map<String, int> _stoppedAt = {};

  int timesCooked(Recipe recipe) => _times[recipe.id] ?? 0;

  /// The stage the user left this dish at (-1 = gathering), or null.
  int? stoppedAt(Recipe recipe) => _stoppedAt[recipe.id];

  void saveProgress(Recipe recipe, int stage) {
    if (_stoppedAt[recipe.id] == stage) return;
    _stoppedAt[recipe.id] = stage;
    notifyListeners();
  }

  void finish(Recipe recipe) {
    _stoppedAt.remove(recipe.id);
    _times[recipe.id] = timesCooked(recipe) + 1;
    notifyListeners();
  }
}
