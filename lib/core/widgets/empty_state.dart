import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Fills the width, so it is centred whatever the parent aligns to.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: c.muted),
          const SizedBox(height: 10),
          Text(message,
              textAlign: TextAlign.center,
              style: AppText.small.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}
