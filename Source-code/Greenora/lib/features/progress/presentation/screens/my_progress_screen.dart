import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/layout/section_header.dart';
import 'package:greenora/features/progress/presentation/widgets/progress_charts.dart';
import 'package:greenora/features/progress/providers/progress_provider.dart';
import 'package:greenora/features/tracker/providers/tasks_provider.dart';
import 'package:material_ui/material_ui.dart';

/// My Progress dashboard displaying live stats and charts for joined gardens,
/// completed lessons, registered events, gardening tasks, and achievements.
class MyProgressScreen extends ConsumerWidget {
  const MyProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final summary = ref.watch(progressSummaryProvider);
    final tasks = ref.watch(tasksManagerProvider);
    final tasksNotifier = ref.read(tasksManagerProvider.notifier);

    final stats = [
      _KpiItem(
        label: 'Joined Gardens',
        value: '${summary.joinedGardensCount}',
        icon: Icons.yard_rounded,
        usePlum: false,
        onTap: () => context.go(AppRoutes.explore),
      ),
      _KpiItem(
        label: 'Completed Lessons',
        value: '${summary.completedLessonsCount}',
        icon: Icons.menu_book_rounded,
        usePlum: true,
        onTap: () => context.go(AppRoutes.learn),
      ),
      _KpiItem(
        label: 'Registered Events',
        value: '${summary.registeredEventsCount}',
        icon: Icons.event_available_rounded,
        usePlum: false,
        onTap: () => context.push(AppRoutes.events),
      ),
      _KpiItem(
        label: 'Gardening Tasks',
        value: '${summary.completedTasksCount}/${summary.totalTasksCount}',
        icon: Icons.task_alt_rounded,
        usePlum: true,
        onTap: () => context.push(AppRoutes.tasks),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              key: const PageStorageKey<String>('my_progress_scroll'),
              padding: AppSpacing.screenPadding,
              children: [
                // 1. Overall progress radial ring hero
                OverallProgressRingCard(summary: summary),
                const SizedBox(height: AppSpacing.xl),

                // 2. KPI statistics grid
                const SectionHeader(
                  title: 'Statistics',
                  subtitle: 'Tap a tile to jump straight to that area',
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 680 ? 4 : 2;
                    const spacing = AppSpacing.md;
                    final itemWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final item in stats)
                          SizedBox(
                            width: itemWidth,
                            child: Card(
                              child: InkWell(
                                onTap: item.onTap,
                                borderRadius: AppRadius.lgAll,
                                child: Padding(
                                  padding: AppSpacing.cardPadding,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: item.usePlum
                                              ? semantic.plumContainer
                                              : semantic.peachTint,
                                          borderRadius: AppRadius.smAll,
                                        ),
                                        child: Icon(
                                          item.icon,
                                          size: AppIconSize.sm,
                                          color: item.usePlum
                                              ? semantic.plumAccent
                                              : semantic.terracottaAccent,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      Text(
                                        item.value,
                                        style: theme.textTheme.headlineMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 3. Charts: Weekly Activity + Breakdown Bars
                const SectionHeader(
                  title: 'Activity & Progress Charts',
                  subtitle: 'Your momentum across every Greenora pillar',
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 760) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: WeeklyActivityBarChart(
                              points: summary.weeklyActivity,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: ProgressBreakdownCard(summary: summary),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        WeeklyActivityBarChart(points: summary.weeklyActivity),
                        const SizedBox(height: AppSpacing.md),
                        ProgressBreakdownCard(summary: summary),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 4. Interactive Gardening Tasks
                SectionHeader(
                  title: 'Gardening Tasks',
                  subtitle:
                      '${summary.completedTasksCount} of ${summary.totalTasksCount} tasks completed',
                  actionLabel: 'Manage',
                  onActionPressed: () => context.push(AppRoutes.tasks),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final task in tasks) ...[
                  Card(
                    child: ListTile(
                      onTap: () => tasksNotifier.toggleTask(task.id),
                      leading: CircleAvatar(
                        backgroundColor: task.isCompleted
                            ? semantic.plumContainer
                            : semantic.peachTint,
                        child: Icon(
                          task.isCompleted
                              ? Icons.check_rounded
                              : task.category.icon,
                          size: AppIconSize.sm,
                          color: task.isCompleted
                              ? semantic.plumAccent
                              : semantic.terracottaAccent,
                        ),
                      ),
                      title: Text(
                        task.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        task.description,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: Icon(
                        task.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: task.isCompleted
                            ? colors.primary
                            : colors.outline,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.xl),

                // 5. Achievements
                SectionHeader(
                  title: 'Achievements',
                  subtitle:
                      '${summary.unlockedAchievementsCount} of ${summary.achievements.length} badges unlocked',
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 720 ? 3 : 2;
                    const spacing = AppSpacing.md;
                    final cardWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final badge in summary.achievements)
                          SizedBox(
                            width: cardWidth,
                            child: Card(
                              color: badge.unlocked
                                  ? theme.cardTheme.color
                                  : colors.surfaceContainerLow,
                              child: Padding(
                                padding: AppSpacing.cardPadding,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: badge.unlocked
                                              ? (badge.usePlumAccent
                                                  ? semantic.plumContainer
                                                  : semantic.peachTint)
                                              : colors.surfaceContainer,
                                          child: Icon(
                                            badge.icon,
                                            size: AppIconSize.sm,
                                            color: badge.unlocked
                                                ? (badge.usePlumAccent
                                                    ? semantic.plumAccent
                                                    : semantic.terracottaAccent)
                                                : colors.outline,
                                          ),
                                        ),
                                        const Spacer(),
                                        Icon(
                                          badge.unlocked
                                              ? Icons.verified_rounded
                                              : Icons.lock_outline_rounded,
                                          size: AppIconSize.xs,
                                          color: badge.unlocked
                                              ? colors.primary
                                              : colors.outline,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      badge.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(
                                      badge.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiItem {
  const _KpiItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.usePlum,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool usePlum;
  final VoidCallback? onTap;
}
