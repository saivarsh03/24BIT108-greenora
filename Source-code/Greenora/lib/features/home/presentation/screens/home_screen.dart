import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Home dashboard tab showing greeting, today's snapshot, and quick care tasks.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Set<String> _completedTasks = {};

  static const List<_QuickTask> _todayTasks = [
    _QuickTask(
      id: 'water_monstera',
      title: 'Water Monstera Deliciosa',
      subtitle: 'Living Room • 250 ml',
      icon: Icons.water_drop_outlined,
    ),
    _QuickTask(
      id: 'mist_fern',
      title: 'Mist Boston Fern',
      subtitle: 'Bathroom Shelf • Humidity boost',
      icon: Icons.grain_rounded,
    ),
    _QuickTask(
      id: 'rotate_pothos',
      title: 'Rotate Golden Pothos',
      subtitle: 'Study Desk • Even sunlight',
      icon: Icons.wb_sunny_outlined,
    ),
  ];

  void _toggleTask(String id) {
    setState(() {
      if (_completedTasks.contains(id)) {
        _completedTasks.remove(id);
      } else {
        _completedTasks.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final doneCount = _completedTasks.length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: AppRadius.smAll,
              ),
              child: Icon(
                Icons.eco_rounded,
                size: AppIconSize.sm,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: ListView(
        key: const PageStorageKey<String>('home_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Text(
            AppConstants.appTagline,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: colors.primaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.xlAll,
              side: BorderSide(color: semantic.cardBorder),
            ),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Care",
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '$doneCount of ${_todayTasks.length} tasks completed',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLowest,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.local_florist_rounded,
                      size: AppIconSize.lg,
                      color: semantic.terracottaAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Daily Checklist',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final task in _todayTasks) ...[
            Card(
              child: ListTile(
                onTap: () => _toggleTask(task.id),
                leading: CircleAvatar(
                  backgroundColor: _completedTasks.contains(task.id)
                      ? semantic.plumContainer
                      : semantic.peachTint,
                  child: Icon(
                    _completedTasks.contains(task.id)
                        ? Icons.check_rounded
                        : task.icon,
                    size: AppIconSize.sm,
                    color: _completedTasks.contains(task.id)
                        ? semantic.plumAccent
                        : semantic.terracottaAccent,
                  ),
                ),
                title: Text(
                  task.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    decoration: _completedTasks.contains(task.id)
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: Text(task.subtitle, style: theme.textTheme.bodySmall),
                trailing: Icon(
                  _completedTasks.contains(task.id)
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: _completedTasks.contains(task.id)
                      ? colors.primary
                      : colors.outline,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _QuickTask {
  const _QuickTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}
