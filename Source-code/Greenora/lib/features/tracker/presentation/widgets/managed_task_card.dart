import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Card representing a personal gardening task with complete, edit, and delete.
class ManagedTaskCard extends StatelessWidget {
  const ManagedTaskCard({
    required this.task,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final GardeningTaskItem task;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final dueLabel = DateFormat.yMMMd().format(task.dueDate);
    final isOverdue = task.isOverdue;

    return Card(
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              onPressed: onToggleComplete,
              tooltip: task.isCompleted
                  ? 'Mark ${task.title} as pending'
                  : 'Complete ${task.title}',
              icon: Icon(
                task.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: task.isCompleted ? colors.primary : colors.outline,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    task.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      task.description,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: isOverdue
                              ? colors.errorContainer
                              : semantic.peachTint,
                          borderRadius: AppRadius.pillAll,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: isOverdue
                                  ? colors.error
                                  : semantic.terracottaAccent,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              isOverdue ? 'Overdue • $dueLabel' : dueLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isOverdue
                                    ? colors.error
                                    : colors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: semantic.plumContainer,
                          borderRadius: AppRadius.pillAll,
                        ),
                        child: Text(
                          task.category.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.plumAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit ${task.title}',
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: AppIconSize.sm,
                    color: semantic.plumAccent,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete ${task.title}',
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: AppIconSize.sm,
                    color: colors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
