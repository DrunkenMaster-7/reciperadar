import 'package:material_ui/material_ui.dart';

import '../../models/recipe.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../common/radar_mark.dart';

/// The recipe photo, used by the card, the sun and the detail screen.
///
/// - A Hero, so the same photo flies from a card into the detail page.
/// - BoxFit.cover, so every photo fills its frame neatly without stretching.
/// - While it loads, a faint still radar holds its place, then the photo fades in.
/// - If the link is broken, a quiet message replaces it instead of an error.
class RecipeImage extends StatelessWidget {
  final Recipe recipe;

  /// Read the dish name out to screen readers. Off where the name is
  /// already printed next to the photo.
  final bool announce;

  /// Pushes the photo in slightly, used for hover and keyboard focus.
  final bool zoomed;

  /// Off for the sun, so its photo doesn't fly into a card by mistake.
  final bool hero;

  const RecipeImage({
    super.key,
    required this.recipe,
    this.announce = false,
    this.zoomed = false,
    this.hero = true,
  });

  @override
  Widget build(BuildContext context) {
    final photo = Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(
          color: AppColors.surface,
          child: Center(
            child: Opacity(
              opacity: 0.35,
              child: RadarMark(size: 40, color: AppColors.muted, animate: false),
            ),
          ),
        ),
        Image.network(
          recipe.imageUrl,
          fit: BoxFit.cover,
          semanticLabel: announce ? recipe.name : null,
          excludeFromSemantics: !announce,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOut,
              child: child,
            );
          },
          errorBuilder: (context, error, stackTrace) => const _PhotoMissing(),
        ),
      ],
    );

    return AnimatedScale(
      scale: zoomed ? 1.06 : 1,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      child: hero ? Hero(tag: 'recipe-photo-${recipe.id}', child: photo) : photo,
    );
  }
}

class _PhotoMissing extends StatelessWidget {
  const _PhotoMissing();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_outlined, color: AppColors.muted),
            const SizedBox(height: 8),
            Text('PHOTO UNAVAILABLE', style: AppType.label),
          ],
        ),
      ),
    );
  }
}
