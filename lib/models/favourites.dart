import 'package:flutter/foundation.dart';

import 'recipe.dart';

/// The dishes the user has kept, by recipe id.
///
/// Owned by [AppShell], the parent that holds the bottom navigation, so the
/// Home tab and the Favourites tab always read the same list.
///
/// Why a ChangeNotifier and not only setState in the parent: the recipe page
/// and the planet pages are pushed with Navigator, so they are separate
/// screens that the parent's setState never rebuilds. Every heart listens to
/// this one object instead, and updates wherever it is on screen.
class Favourites extends ChangeNotifier {
  // Newest first, so the shelf shows what you just saved at the top.
  final List<String> _ids = [];

  int get count => _ids.length;

  bool contains(Recipe recipe) => _ids.contains(recipe.id);

  /// Saves the dish if it isn't saved, removes it if it is.
  /// Returns true when the dish is now saved.
  bool toggle(Recipe recipe) {
    final saved = !_ids.remove(recipe.id);
    if (saved) _ids.insert(0, recipe.id);
    notifyListeners();
    return saved;
  }

  /// Puts a removed dish back where it was (used by Undo).
  void restore(Recipe recipe, int position) {
    if (_ids.contains(recipe.id)) return;
    _ids.insert(position.clamp(0, _ids.length), recipe.id);
    notifyListeners();
  }

  int positionOf(Recipe recipe) => _ids.indexOf(recipe.id);

  /// The saved dishes, newest first, picked out of [from].
  List<Recipe> savedFrom(List<Recipe> from) {
    final byId = {for (final recipe in from) recipe.id: recipe};
    return [
      for (final id in _ids)
        if (byId[id] != null) byId[id]!,
    ];
  }
}
