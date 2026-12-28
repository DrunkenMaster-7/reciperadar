import 'package:material_ui/material_ui.dart';

import '../../models/favourites.dart';
import '../../models/recipe.dart';
import '../../services/cues.dart';
import '../../theme/app_colors.dart';

/// The heart that keeps a dish on your shelf. Used on every card and on
/// the recipe page.
///
/// - Saffron when saved, because saffron is the app's one accent: the
///   heart is "the thing that matters" on a card you have kept.
/// - A short pop when you save, so the action is felt, not just seen.
///   It stays still when the device asks for reduced motion.
/// - Removing shows an Undo bar, so a mis-tap never loses a dish.
/// - 44px round target, readable over any photo, like the back button.
class FavouriteButton extends StatelessWidget {
  final Recipe recipe;
  final Favourites favourites;

  const FavouriteButton({super.key, required this.recipe, required this.favourites});

  void _toggle(BuildContext context) {
    final position = favourites.positionOf(recipe);
    final saved = favourites.toggle(recipe);
    Cues.toggle();

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    if (!saved) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${recipe.name} removed from favourites'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => favourites.restore(recipe, position),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ListenableBuilder(
      listenable: favourites,
      builder: (context, _) {
        final saved = favourites.contains(recipe);
        final label = saved ? 'Remove ${recipe.name} from favourites' : 'Save ${recipe.name} to favourites';

        return Tooltip(
          message: saved ? 'Remove from favourites' : 'Save to favourites',
          child: Semantics(
            toggled: saved,
            child: Material(
              color: AppColors.ink.withValues(alpha: 0.72),
              shape: CircleBorder(side: BorderSide(color: saved ? AppColors.saffron : AppColors.hairline)),
              clipBehavior: Clip.antiAlias,
              child: SizedBox.square(
                dimension: 44,
                child: IconButton(
                  onPressed: () => _toggle(context),
                  padding: EdgeInsets.zero,
                  icon: TweenAnimationBuilder<double>(
                    // A new key each time it is saved restarts the pop.
                    key: ValueKey(saved),
                    tween: Tween(begin: saved && !reduceMotion ? 0.6 : 1, end: 1),
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutBack,
                    builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                    child: Icon(
                      saved ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: saved ? AppColors.saffron : AppColors.cream,
                      semanticLabel: label,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

