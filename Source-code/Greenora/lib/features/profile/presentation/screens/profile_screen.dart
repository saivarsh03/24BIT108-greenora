import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/app/theme/theme_provider.dart';
import 'package:greenora/features/progress/providers/progress_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Profile tab with grower snapshot and appearance settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final summary = ref.watch(progressSummaryProvider);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        key: const PageStorageKey<String>('profile_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.person_rounded,
                      size: AppIconSize.lg,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Greenora Grower',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Growing a calmer, greener home.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            color: colors.primaryContainer.withValues(alpha: 0.6),
            child: ListTile(
              onTap: () => context.push(AppRoutes.myProgress),
              leading: CircleAvatar(
                backgroundColor: colors.surfaceContainerLowest,
                child: Icon(
                  Icons.insights_rounded,
                  size: AppIconSize.sm,
                  color: semantic.terracottaAccent,
                ),
              ),
              title: Text(
                'My Progress',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              subtitle: Text(
                '${(summary.overallProgress * 100).round()}% overall • ${summary.unlockedAchievementsCount} badges unlocked',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_rounded,
                color: semantic.terracottaAccent,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              onTap: () => context.push(AppRoutes.tasks),
              leading: CircleAvatar(
                backgroundColor: semantic.plumContainer,
                child: Icon(
                  Icons.task_alt_rounded,
                  size: AppIconSize.sm,
                  color: semantic.plumAccent,
                ),
              ),
              title: Text(
                'Gardening Tasks',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${summary.completedTasksCount} of ${summary.totalTasksCount} tasks completed',
                style: theme.textTheme.bodySmall,
              ),
              trailing: Icon(
                Icons.arrow_forward_rounded,
                color: semantic.plumAccent,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Preferences',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: semantic.terracottaAccent,
                  ),
                  title: const Text('Dark Theme'),
                  subtitle: Text(
                    themeMode == ThemeMode.system
                        ? 'Following system setting'
                        : (isDark ? 'Enabled' : 'Disabled'),
                  ),
                  trailing: Switch(
                    value: isDark,
                    onChanged: (value) {
                      ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.notifications_none_rounded,
                    color: semantic.plumAccent,
                  ),
                  title: const Text('Care Reminders'),
                  subtitle: const Text('Daily watering nudges'),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.outline,
                  ),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: semantic.plumAccent,
                  ),
                  title: const Text('About Greenora'),
                  subtitle: const Text('Version 1.0.0'),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.outline,
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
