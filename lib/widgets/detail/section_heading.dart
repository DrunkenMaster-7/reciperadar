import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';

/// A numbered section opener, like a chapter in a printed cookbook:
///
///   01 ────────────────
///   What you need
class SectionHeading extends StatelessWidget {
  final String number;
  final String title;
  final Widget? art; // a small illustration at the end of the rule

  const SectionHeading({super.key, required this.number, required this.title, this.art});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(number, style: AppType.label.copyWith(color: AppColors.saffron)),
            const SizedBox(width: 12),
            const Expanded(
              child: Divider(height: 1, thickness: 1, color: AppColors.hairline),
            ),
            if (art != null) ...[const SizedBox(width: 12), art!],
          ],
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(title, style: AppType.title.copyWith(fontSize: 26)),
        ),
      ],
    );
  }
}
