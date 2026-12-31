import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/app/theme/theme_provider.dart';
import 'package:greenora/core/widgets/layout/section_header.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:greenora/features/profile/presentation/widgets/edit_profile_sheet.dart';
import 'package:greenora/features/profile/providers/profile_provider.dart';
import 'package:greenora/features/progress/providers/progress_provider.dart';
import 'package:greenora/features/tracker/providers/tasks_provider.dart';
import 'package:greenora/models/garden.dart';
import 'package:material_ui/material_ui.dart';

/// User Profile screen displaying profile photo, editable details, joined and
/// saved gardens, learning history, activity history, and app preferences.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openEditProfile(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final profile = ref.read(profileProvider);
    await showEditProfileSheet(
      context: context,
      profile: profile,
      onSave: ({
        required displayName,
        required bio,
        required location,
        required gardenStyle,
        avatarBytes,
        clearAvatar = false,
      }) {
        ref.read(profileProvider.notifier).updateProfile(
              displayName: displayName,
              bio: bio,
              location: location,
              gardenStyle: gardenStyle,
              avatarBytes: avatarBytes,
              clearAvatar: clearAvatar,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Profile updated.')),
            );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    final profile = ref.watch(profileProvider);
    final themeMode = ref.watch(themeModeProvider);
    final summary = ref.watch(progressSummaryProvider);
    final exploreState = ref.watch(exploreProvider);
    final learnState = ref.watch(learnProvider);
    final eventsState = ref.watch(eventsProvider);
    final tasks = ref.watch(tasksManagerProvider);
    final communityState = ref.watch(communityProvider);
    final isDark = theme.brightness == Brightness.dark;

    final joinedGardens = ExploreSeedData.gardens
        .where((g) => exploreState.joinedGardenIds.contains(g.id))
        .toList();
    final savedGardens = ExploreSeedData.gardens
        .where((g) => exploreState.favoriteIds.contains(g.id))
        .toList();

    final learningHistory = LearnSeedData.topics.where((topic) {
      return learnState.completedIds.contains(topic.id) ||
          learnState.completedStepsCount(topic.id) > 0;
    }).toList();

    // Assemble dynamic recent activity items from live app interactions.
    final activityItems = <_ActivityEntry>[
      for (final garden in joinedGardens)
        _ActivityEntry(
          title: 'Joined ${garden.name}',
          subtitle: garden.category.label,
          icon: Icons.group_add_rounded,
        ),
      for (final topic in LearnSeedData.topics.where(
        (t) => learnState.completedIds.contains(t.id),
      ))
        _ActivityEntry(
          title: 'Completed "${topic.title}"',
          subtitle: topic.category.label,
          icon: Icons.menu_book_rounded,
          usePlum: true,
        ),
      for (final event in EventsSeedData.events.where(
        (e) => eventsState.rsvpEventIds.contains(e.id),
      ))
        _ActivityEntry(
          title: 'Registered for ${event.title}',
          subtitle: '${event.dateLabel} • ${event.timeRange}',
          icon: Icons.event_available_rounded,
        ),
      for (final task in tasks.where((t) => t.isCompleted).take(3))
        _ActivityEntry(
          title: 'Finished task: ${task.title}',
          subtitle: task.category.label,
          icon: Icons.check_circle_outline_rounded,
          usePlum: true,
        ),
      if (communityState.likedPostIds.isNotEmpty)
        _ActivityEntry(
          title:
              'Liked ${communityState.likedPostIds.length} community ${communityState.likedPostIds.length == 1 ? 'post' : 'posts'}',
          subtitle: 'Community Feed',
          icon: Icons.favorite_outline_rounded,
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () => _openEditProfile(context, ref),
            tooltip: 'Edit profile',
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              key: const PageStorageKey<String>('profile_scroll'),
              padding: AppSpacing.screenPadding,
              children: [
                // 1. Profile header card with photo & editable details
                Card(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _openEditProfile(context, ref),
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 34,
                                    backgroundColor: colors.primaryContainer,
                                    backgroundImage: profile.avatarBytes != null
                                        ? MemoryImage(profile.avatarBytes!)
                                        : null,
                                    child: profile.avatarBytes == null
                                        ? Icon(
                                            Icons.person_rounded,
                                            size: AppIconSize.lg,
                                            color: colors.onPrimaryContainer,
                                          )
                                        : null,
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: colors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.surfaceContainerLowest,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        size: 12,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.displayName,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    profile.bio,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (profile.location.isNotEmpty)
                              Chip(
                                avatar: Icon(
                                  Icons.location_on_outlined,
                                  size: AppIconSize.xs,
                                  color: semantic.terracottaAccent,
                                ),
                                label: Text(profile.location),
                              ),
                            if (profile.gardenStyle.isNotEmpty)
                              Chip(
                                avatar: Icon(
                                  Icons.eco_outlined,
                                  size: AppIconSize.xs,
                                  color: semantic.plumAccent,
                                ),
                                label: Text(profile.gardenStyle),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _openEditProfile(context, ref),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: AppIconSize.sm,
                            ),
                            label: const Text('Edit Profile'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 2. Quick Hub links: My Progress & Gardening Tasks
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

                // 3. Joined Gardens
                SectionHeader(
                  title: 'Joined Gardens',
                  subtitle: '${joinedGardens.length} joined',
                  actionLabel: 'Explore',
                  onActionPressed: () => context.go(AppRoutes.explore),
                ),
                const SizedBox(height: AppSpacing.sm),
                _GardenMiniList(
                  gardens: joinedGardens,
                  emptyMessage:
                      'Join a community garden from Explore to see it here.',
                ),
                const SizedBox(height: AppSpacing.xl),

                // 4. Saved Gardens
                SectionHeader(
                  title: 'Saved Gardens',
                  subtitle: '${savedGardens.length} favorited',
                ),
                const SizedBox(height: AppSpacing.sm),
                _GardenMiniList(
                  gardens: savedGardens,
                  emptyMessage: 'Tap the heart icon on any garden to save it.',
                ),
                const SizedBox(height: AppSpacing.xxl),

                // 5. Learning History
                SectionHeader(
                  title: 'Learning History',
                  subtitle: '${summary.completedLessonsCount} completed',
                  actionLabel: 'Learn',
                  onActionPressed: () => context.go(AppRoutes.learn),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (learningHistory.isEmpty)
                  const _EmptySectionCard(
                    icon: Icons.menu_book_outlined,
                    message:
                        'Start checking off steps in the Learning Hub to build your history.',
                  )
                else
                  for (final topic in learningHistory) ...[
                    Card(
                      child: ListTile(
                        onTap: () => context.push(
                          AppRoutes.learningTopicPath(topic.id),
                        ),
                        leading: AppImage(
                          assetPath: topic.imageAsset,
                          width: 48,
                          height: 48,
                          cacheWidth: 160,
                          borderRadius: AppRadius.smAll,
                          semanticLabel: topic.semanticLabel,
                          fallbackIcon: topic.fallbackIcon,
                        ),
                        title: Text(
                          topic.title,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          learnState.completedIds.contains(topic.id)
                              ? 'Completed • 100%'
                              : '${learnState.completedStepsCount(topic.id)}/${topic.steps.length} steps done',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: Icon(
                          learnState.completedIds.contains(topic.id)
                              ? Icons.check_circle_rounded
                              : Icons.chevron_right_rounded,
                          color: learnState.completedIds.contains(topic.id)
                              ? colors.primary
                              : colors.outline,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                const SizedBox(height: AppSpacing.xl),

                // 6. Activity History
                SectionHeader(
                  title: 'Activity History',
                  subtitle: '${activityItems.length} recent actions',
                ),
                const SizedBox(height: AppSpacing.sm),
                if (activityItems.isEmpty)
                  const _EmptySectionCard(
                    icon: Icons.history_rounded,
                    message: 'Your recent gardening actions will appear here.',
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < activityItems.length; i++) ...[
                          ListTile(
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: activityItems[i].usePlum
                                  ? semantic.plumContainer
                                  : semantic.peachTint,
                              child: Icon(
                                activityItems[i].icon,
                                size: AppIconSize.xs,
                                color: activityItems[i].usePlum
                                    ? semantic.plumAccent
                                    : semantic.terracottaAccent,
                              ),
                            ),
                            title: Text(
                              activityItems[i].title,
                              style: theme.textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              activityItems[i].subtitle,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          if (i < activityItems.length - 1)
                            const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xxl),

                // 7. Preferences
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
                            ref.read(themeModeProvider.notifier).setThemeMode(
                                  value ? ThemeMode.dark : ThemeMode.light,
                                );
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
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GardenMiniList extends StatelessWidget {
  const _GardenMiniList({
    required this.gardens,
    required this.emptyMessage,
  });

  final List<Garden> gardens;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (gardens.isEmpty) {
      return _EmptySectionCard(
        icon: Icons.yard_outlined,
        message: emptyMessage,
      );
    }

    return Column(
      children: [
        for (final garden in gardens) ...[
          Card(
            child: ListTile(
              onTap: () => context.push(AppRoutes.gardenDetailPath(garden.id)),
              leading: AppImage(
                assetPath: garden.imageAsset,
                width: 48,
                height: 48,
                cacheWidth: 160,
                borderRadius: AppRadius.smAll,
                semanticLabel: garden.semanticLabel,
                fallbackIcon: garden.fallbackIcon,
              ),
              title: Text(garden.name, style: theme.textTheme.titleSmall),
              subtitle: Text(garden.location, style: theme.textTheme.bodySmall),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          if (garden != gardens.last) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  const _EmptySectionCard({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Icon(icon, color: context.appColors.plumAccent),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityEntry {
  const _ActivityEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.usePlum = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool usePlum;
}
