import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_space.dart';
import '../../theme/app_type.dart';
import 'radar_mark.dart';
import 'round_button.dart';

/// Brand on the left; an optional note and the sound switch on the right.
/// Sits at the top of both tabs, so the app keeps one face.
class Masthead extends StatelessWidget {
  final String? note; // e.g. today's edition

  const Masthead({super.key, this.note});

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: Row(
        children: [
          const RadarMark(size: 24),
          const SizedBox(width: AppSpace.md),
          Text('RECIPERADAR', style: AppType.label.copyWith(color: AppColors.cream, letterSpacing: 3)),
          const Spacer(),
          // On the narrowest phones the note would push the sound switch
          // off screen; the page below already says where you are.
          if (note != null && MediaQuery.sizeOf(context).width >= 400) ...[
            Flexible(
              child: Text(note.toUpperCase(), style: AppType.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: AppSpace.lg),
          ],
          const SoundToggle(),
        ],
      ),
    );
  }
}
