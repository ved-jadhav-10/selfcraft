import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/today_provider.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_add_field.dart';
import '../../../core/widgets/n_checkbox.dart';
import '../domain/task_groups.dart';
import '../providers.dart';

/// Pick tasks from the backlog (and anything overdue) to do today.
Future<void> showPlanMyDay(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _PlanMyDaySheet(),
    );

class _PlanMyDaySheet extends ConsumerStatefulWidget {
  const _PlanMyDaySheet();

  @override
  ConsumerState<_PlanMyDaySheet> createState() => _PlanMyDaySheetState();
}

class _PlanMyDaySheetState extends ConsumerState<_PlanMyDaySheet> {
  final Set<String> _picked = {};
  final _newTask = TextEditingController();

  @override
  void dispose() {
    _newTask.dispose();
    super.dispose();
  }

  /// New tasks go to the backlog already picked, so the button adds them to today.
  Future<void> _create(String title) async {
    final task = await ref.read(taskRepositoryProvider).create(title: title);
    if (mounted) setState(() => _picked.add(task.id));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final today = ref.watch(todayProvider);
    final groups = groupTasks(ref.watch(allTasksProvider).value ?? const <Task>[], today);
    final candidates = [...groups.overdue, ...groups.someday];

    Future<void> add() async {
      final repo = ref.read(taskRepositoryProvider);
      // A task that was typed but not added yet still counts.
      final typed = _newTask.text.trim();
      if (typed.isNotEmpty) await repo.create(title: typed, day: dayKey(today));
      for (final id in _picked) {
        await repo.schedule(id, dayKey(today));
      }
      if (context.mounted) Navigator.pop(context);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
          child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Plan my day', style: AppText.h2.copyWith(color: c.text)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('Pick what you will do today from your backlog.',
                style: AppText.small.copyWith(color: c.muted)),
          ),
          InlineAddField(hint: 'Add a new task', controller: _newTask, onAdd: _create),
          if (candidates.isEmpty)
            const Flexible(
              child: SingleChildScrollView(
                child: EmptyState(icon: Icons.inbox_rounded, message: 'Your backlog is empty.\nAdd a new task above.'),
              ),
            )
          else
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final t in candidates)
                  InkWell(
                    onTap: () => setState(() => _picked.contains(t.id) ? _picked.remove(t.id) : _picked.add(t.id)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      child: Row(children: [
                        NCheckbox(
                          label: t.title,
                          value: _picked.contains(t.id),
                          onChanged: (v) => setState(() => v ? _picked.add(t.id) : _picked.remove(t.id)),
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: Text(t.title, style: AppText.body.copyWith(color: c.text))),
                        if (t.day != null) Text('Overdue', style: AppText.small.copyWith(color: c.muted)),
                      ]),
                    ),
                  ),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: ListenableBuilder(
                listenable: _newTask,
                builder: (context, _) {
                  final count = _picked.length + (_newTask.text.trim().isEmpty ? 0 : 1);
                  return FilledButton(
                    style: FilledButton.styleFrom(
                  backgroundColor: c.text,
                  foregroundColor: c.background,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: count == 0 ? null : add,
                    child: Text(count == 0 ? 'Pick some tasks' : 'Add $count to today'),
                  );
                },
              ),
            ),
          ),
        ]),
      )),
    );
  }
}

/// Small header button that opens [showPlanMyDay].
class PlanMyDayButton extends StatelessWidget {
  const PlanMyDayButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextButton.icon(
      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
      onPressed: () => showPlanMyDay(context),
      icon: Icon(Icons.playlist_add_rounded, size: 16, color: c.muted),
      label: Text('Plan my day', style: AppText.small.copyWith(color: c.muted)),
    );
  }
}
