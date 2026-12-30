import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';

/// A big number with a small label underneath, for stats rows.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const style = AppText.monoLarge;
    // Read as one phrase: "Current streak, 5d".
    return Semantics(
      container: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A long number shrinks to fit its column instead of wrapping. The height
          // stays the same, so labels in a row still line up.
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              height: MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Text(value, maxLines: 1, softWrap: false, style: style.copyWith(color: c.text)),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppText.small.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}
