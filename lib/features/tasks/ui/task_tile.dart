import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/tables/tasks.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/today_provider.dart';
import '../../../core/widgets/n_checkbox.dart';
import '../../../core/widgets/tag_chip.dart';
import '../providers.dart';
import 'clear_tasks.dart';

const priorityLabels = ['None', 'Low', 'Medium', 'High'];
const priorityColors = [TagColor.gray, TagColor.blue, TagColor.orange, TagColor.red];

/// One task row: checkbox, title, and small tags for priority and carry-over.
class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task, this.today, this.onTap});

  final Task task;

  /// When given, a task planned for an earlier day shows a "Carried over" tag.
  final DateTime? today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final done = task.status == TaskStatus.done;
    final carried = !done &&
        today != null &&
        task.day != null &&
        parseDay(task.day!).isBefore(dateOnly(today!));
    final subs = ref.watch(subtasksProvider(task.id)).value ?? const [];
    final subsDone = subs.where((s) => s.done).length;

    final tile = InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NCheckbox(
              label: task.title,
              value: done,
              onChanged: (v) => ref
                  .read(taskRepositoryProvider)
                  .setStatus(task.id, v ? TaskStatus.done : TaskStatus.todo),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppText.body.copyWith(
                        color: done ? c.muted : c.text,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: c.muted,
                      ),
                    ),
                    if (carried || task.priority > 0 || subs.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (task.priority > 0)
                              TagChip(
                                label: priorityLabels[task.priority],
                                color: priorityColors[task.priority],
                              ),
                            if (carried) const TagChip(label: 'Carried over', color: TagColor.yellow),
                            if (subs.isNotEmpty)
                              Text('$subsDone/${subs.length}',
                                  style: AppText.mono.copyWith(color: c.muted, fontSize: 12)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final repo = ref.read(taskRepositoryProvider);
    final DateTime todayDate = today ?? ref.read(todayProvider);
    SlidableAction action(String label, IconData icon, TagColor color, VoidCallback onPressed) => SlidableAction(
          onPressed: (_) => onPressed(),
          backgroundColor: c.tag(color).background,
          foregroundColor: c.tag(color).foreground,
          icon: icon,
          label: label,
        );

    void toggleDone() => repo.setStatus(task.id, done ? TaskStatus.todo : TaskStatus.done);
    final day = task.day;
    final tomorrow = dayKey(DateTime(todayDate.year, todayDate.month, todayDate.day + 1));
    void delete() => clearTasks(context, repo, [task]);

    // The two most useful places to move it, leaving out where it already is.
    final moves = done
        ? const <(String, IconData, TagColor, VoidCallback)>[]
        : [
            if (day != dayKey(todayDate))
              ('Today', Icons.today_rounded, TagColor.blue, () => repo.schedule(task.id, dayKey(todayDate))),
            if (day != tomorrow)
              ('Tomorrow', Icons.event_repeat_rounded, TagColor.blue, () => repo.schedule(task.id, tomorrow)),
            if (day != null)
              ('Someday', Icons.inbox_rounded, TagColor.gray, () => repo.schedule(task.id, null)),
          ].take(2).toList();

    // Swipe right to complete; swipe left to move or delete it.
    // Screen readers cannot swipe rows, so the same actions are offered as custom actions.
    return Slidable(
      key: ValueKey(task.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          action(done ? 'Undo' : 'Done', done ? Icons.undo_rounded : Icons.check_rounded, TagColor.green, toggleDone),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25 * (moves.length + 1),
        children: [
          for (final (label, icon, color, onPressed) in moves) action(label, icon, color, onPressed),
          action('Delete', Icons.delete_rounded, TagColor.red, delete),
        ],
      ),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: done ? 'Mark not done' : 'Mark done'): toggleDone,
          for (final (label, _, _, onPressed) in moves)
            CustomSemanticsAction(label: 'Move to ${label.toLowerCase()}'): onPressed,
          const CustomSemanticsAction(label: 'Delete task'): delete,
        },
        child: tile,
      ),
    );
  }
}
