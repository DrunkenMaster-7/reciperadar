import 'package:material_ui/material_ui.dart';

import '../../services/cues.dart';
import '../../theme/app_colors.dart';

/// A round 44px icon button that stays readable over photos and planets.
/// 44px is the smallest comfortable touch target on a phone.
class RoundButton extends StatelessWidget {
  final IconData icon;
  final String label; // tooltip and screen-reader name
  final VoidCallback onTap;

  const RoundButton({super.key, required this.icon, required this.label, required this.onTap});

  /// The back button used on every inner screen.
  factory RoundButton.back(BuildContext context) => RoundButton(
        icon: Icons.arrow_back,
        label: 'Back',
        onTap: () {
          Cues.back();
          Navigator.of(context).maybePop();
        },
      );

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: AppColors.ink.withValues(alpha: 0.72),
        shape: const CircleBorder(side: BorderSide(color: AppColors.hairline)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icon, size: 20, color: AppColors.cream, semanticLabel: label),
          ),
        ),
      ),
    );
  }
}

/// Sound on / off, shown in the masthead.
class SoundToggle extends StatelessWidget {
  const SoundToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: Cues.soundOn,
      builder: (context, on, _) => RoundButton(
        icon: on ? Icons.volume_up_outlined : Icons.volume_off_outlined,
        label: on ? 'Sound is on' : 'Sound is off',
        onTap: Cues.toggleSound,
      ),
    );
  }
}
