import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/inline_add_field.dart';
import '../providers.dart';

/// "+ Add a task" row.
/// Pass a day key to plan the task for that day, or null for the backlog.
class QuickAddTask extends ConsumerWidget {
  const QuickAddTask({super.key, this.day, this.hint = 'Add a task'});

  final String? day;
  final String hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InlineAddField(
        hint: hint,
        onAdd: (title) => ref.read(taskRepositoryProvider).create(title: title, day: day),
      );
}
