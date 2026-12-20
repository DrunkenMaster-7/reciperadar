import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';

/// One fact about a recipe: a big value and a small label.
class Stat {
  final String value;
  final String label;

  const Stat({required this.value, required this.label});
}

/// A row of facts between two thin rules, with big numbers and small labels.
/// The values are worked out from the recipe, never typed in by hand.
class StatStrip extends StatelessWidget {
  final List<Stat> stats;

  const StatStrip({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.hairline),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++)
            Expanded(
              child: Container(
                padding: EdgeInsets.fromLTRB(i == 0 ? 0 : 16, 18, 12, 18),
                decoration: i == 0
                    ? null
                    : const BoxDecoration(
                        border: Border(
                          left: BorderSide(color: AppColors.hairline),
                        ),
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(stats[i].label.toUpperCase(), style: AppType.label, maxLines: 1),
                    ),
                    const SizedBox(height: 10),
                    // Fixed height keeps every column the same, so the
                    // dividing rules line up. Long words shrink to fit.
                    SizedBox(
                      height: 44,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          stats[i].value,
                          style: AppType.headline.copyWith(fontSize: 40),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
