import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/theme/colors.dart';
import '../data/task_repository.dart';
import '../domain/task_groups.dart';
import '../providers.dart';

/// Removes tasks and offers to undo it.
Future<void> clearTasks(BuildContext context, TaskRepository repo, Iterable<Task> tasks) async {
  final ids = [for (final t in tasks) t.id];
  if (ids.isEmpty) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  await repo.clear(ids);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(ids.length == 1 ? 'Task deleted' : '${ids.length} tasks cleared'),
      persist: false,
      action: SnackBarAction(label: 'Undo', onPressed: () => repo.restore(ids)),
    ));
}

enum _Clear { done, overdue, all }

/// Menu in the Plan header for clearing tasks in bulk.
class ClearTasksMenu extends ConsumerWidget {
  const ClearTasksMenu({super.key, required this.tasks, required this.groups});

  final List<Task> tasks;
  final TaskGroups groups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<Task> pick(_Clear what) => switch (what) {
          _Clear.done => groups.done,
          _Clear.overdue => groups.overdue,
          _Clear.all => tasks,
        };
    const labels = {_Clear.done: 'Clear done', _Clear.overdue: 'Clear overdue', _Clear.all: 'Clear all tasks'};

    Future<void> clear(_Clear what) async {
      final chosen = pick(what);
      final repo = ref.read(taskRepositoryProvider);
      if (what == _Clear.all && await _confirmAll(context, chosen.length) != true) return;
      if (context.mounted) await clearTasks(context, repo, chosen);
    }

    return PopupMenuButton<_Clear>(
      tooltip: 'Clear tasks',
      icon: Icon(Icons.delete_sweep_rounded, size: 22, color: context.colors.muted),
      onSelected: clear,
      itemBuilder: (_) => [
        for (final what in _Clear.values)
          PopupMenuItem(
            value: what,
            enabled: pick(what).isNotEmpty,
            child: Text('${labels[what]} (${pick(what).length})'),
          ),
      ],
    );
  }

  Future<bool?> _confirmAll(BuildContext context, int count) => showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Clear all tasks?'),
          content: Text('This removes ${count == 1 ? 'your only task' : 'all $count tasks'}, '
              'including the backlog and anything planned for later.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear all')),
          ],
        ),
      );
}
