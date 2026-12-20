import 'package:material_ui/material_ui.dart';

import '../../theme/app_type.dart';
import '../../utils/format.dart';

/// One step of the method, with a large italic number so a cook
/// glancing back at the screen can find their place quickly.
class StepRow extends StatelessWidget {
  final int number;
  final String text;

  const StepRow({super.key, required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Text(
              twoDigits(number),
              style: AppType.headlineItalic.copyWith(fontSize: 30, height: 1.1),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: AppType.body),
            ),
          ),
        ],
      ),
    );
  }
}
