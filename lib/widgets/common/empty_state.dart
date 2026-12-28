import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';
import 'illustrations.dart';

/// What the app says when a list has nothing in it: a search with no
/// matches, or a shelf with no favourites yet.
///
/// An empty screen should never be a dead end, so it always says why it is
/// empty and offers the next step (Norman: help users recover).
class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final List<EmptyAction> actions;

  const EmptyState({super.key, required this.title, required this.message, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xxxl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The empty handi: nothing cooking yet.
              const HandiArt(size: 84, steam: false),
              const SizedBox(height: AppSpace.xl),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppType.headline.copyWith(fontSize: 32, height: 1.1),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(color: AppColors.muted, fontSize: 16),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: AppSpace.xl),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpace.md,
                  runSpacing: AppSpace.md,
                  children: [for (final action in actions) _ActionButton(action: action)],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyAction {
  final String label;
  final VoidCallback onTap;

  const EmptyAction({required this.label, required this.onTap});
}

class _ActionButton extends StatelessWidget {
  final EmptyAction action;

  const _ActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: action.onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        side: const BorderSide(color: AppColors.saffron),
        foregroundColor: AppColors.saffron,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpace.xs)),
      ),
      child: Text(action.label.toUpperCase(), style: AppType.label.copyWith(color: AppColors.saffron)),
    );
  }
}
