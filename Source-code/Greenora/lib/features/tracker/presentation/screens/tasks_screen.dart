import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/tracker/presentation/widgets/managed_task_card.dart';
import 'package:greenora/features/tracker/presentation/widgets/task_form_sheet.dart';
import 'package:greenora/features/tracker/providers/tasks_provider.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:material_ui/material_ui.dart';

/// Full Gardening Tasks manager with Pending and Completed tabs, creation,
/// descriptions, due dates, editing, deletion, completion, and local storage.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  void _openCreateSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskFormSheet(
        onSave: ({
          required title,
          required description,
          required dueDate,
          required category,
        }) {
          ref.read(tasksManagerProvider.notifier).addTask(
                title: title,
                description: description,
                dueDate: dueDate,
                category: category,
              );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('Added task "$title".')),
            );
        },
      ),
    );
  }

  void _openEditSheet(
    BuildContext context,
    WidgetRef ref,
    GardeningTaskItem task,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TaskFormSheet(
        initialTask: task,
        onSave: ({
          required title,
          required description,
          required dueDate,
          required category,
        }) {
          ref.read(tasksManagerProvider.notifier).updateTask(
                taskId: task.id,
                title: title,
                description: description,
                dueDate: dueDate,
                category: category,
              );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('Updated task "$title".')),
            );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    GardeningTaskItem task,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('Remove "${task.title}" from your gardening tasks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ref.read(tasksManagerProvider.notifier).deleteTask(task.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Deleted "${task.title}".')),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingTasksProvider);
    final completed = ref.watch(completedTasksProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gardening Tasks'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Pending (${pending.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'gardening_tasks_add_fab',
          onPressed: () => _openCreateSheet(context, ref),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Task'),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
            children: [
              _TasksTabList(
                key: const PageStorageKey<String>('tasks_pending_tab'),
                tasks: pending,
                emptyMessage: 'All caught up! Add a new gardening task.',
                onToggle: (task) =>
                    ref.read(tasksManagerProvider.notifier).toggleTask(task.id),
                onEdit: (task) => _openEditSheet(context, ref, task),
                onDelete: (task) => _confirmDelete(context, ref, task),
              ),
              _TasksTabList(
                key: const PageStorageKey<String>('tasks_completed_tab'),
                tasks: completed,
                emptyMessage: 'No completed tasks yet.',
                onToggle: (task) =>
                    ref.read(tasksManagerProvider.notifier).toggleTask(task.id),
                onEdit: (task) => _openEditSheet(context, ref, task),
                onDelete: (task) => _confirmDelete(context, ref, task),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TasksTabList extends StatelessWidget {
  const _TasksTabList({
    required this.tasks,
    required this.emptyMessage,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<GardeningTaskItem> tasks;
  final String emptyMessage;
  final ValueChanged<GardeningTaskItem> onToggle;
  final ValueChanged<GardeningTaskItem> onEdit;
  final ValueChanged<GardeningTaskItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    if (tasks.isEmpty) {
      return Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: AppIconSize.xl,
                    color: semantic.plumAccent,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    emptyMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            96,
          ),
          itemCount: tasks.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final task = tasks[index];
            return ManagedTaskCard(
              task: task,
              onToggleComplete: () => onToggle(task),
              onEdit: () => onEdit(task),
              onDelete: () => onDelete(task),
            );
          },
        ),
      ),
    );
  }
}
