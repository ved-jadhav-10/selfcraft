import 'package:material_ui/material_ui.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';

/// Credits Open Food Facts. Their licence (ODbL) asks for this wherever the data is shown.
class FoodCredit extends StatelessWidget {
  const FoodCredit({super.key});

  static const text = 'Food data from Open Food Facts (openfoodfacts.org), '
      'under the Open Database License (ODbL).';

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.small.copyWith(color: context.colors.muted));
}
