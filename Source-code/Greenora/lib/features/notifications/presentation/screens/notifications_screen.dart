import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/notifications/providers/notifications_provider.dart';
import 'package:greenora/models/app_notification.dart';
import 'package:material_ui/material_ui.dart';

/// In-app Notification Center displaying announcements, events, and reminders
/// with persistent read/unread status.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final state = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final items = ref.watch(filteredNotificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: notifier.markAllAsRead,
              child: const Text('Mark all read'),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text('Unread ($unreadCount)'),
                        selected: state.unreadOnly,
                        onSelected: (_) => notifier.toggleUnreadOnly(),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: const Text('All'),
                        selected: state.selectedCategory == null,
                        onSelected: (_) => notifier.selectCategory(null),
                      ),
                      for (final category in AppNotificationCategory.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(category.label),
                          selected: state.selectedCategory == category,
                          onSelected: (_) => notifier.selectCategory(category),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (items.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          Icon(
                            Icons.notifications_off_outlined,
                            size: AppIconSize.xl,
                            color: semantic.plumAccent,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'All caught up!',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'No notifications match your current filter.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final item in items) ...[
                    Builder(
                      builder: (context) {
                        final isRead = state.readIds.contains(item.id);
                        return Card(
                          color: isRead
                              ? theme.cardTheme.color
                              : colors.primaryContainer.withValues(alpha: 0.45),
                          child: ListTile(
                            onTap: () {
                              notifier.markAsRead(item.id);
                              context.push(item.targetRoute);
                            },
                            contentPadding: AppSpacing.compactCardPadding,
                            leading: CircleAvatar(
                              backgroundColor: isRead
                                  ? colors.surfaceContainer
                                  : (item.category ==
                                          AppNotificationCategory.announcement
                                      ? semantic.terracottaContainer
                                      : semantic.plumContainer),
                              child: Icon(
                                item.category.icon,
                                size: AppIconSize.sm,
                                color: isRead
                                    ? colors.onSurfaceVariant
                                    : (item.category ==
                                            AppNotificationCategory.announcement
                                        ? semantic.terracottaAccent
                                        : semantic.plumAccent),
                              ),
                            ),
                            title: Row(
                              children: [
                                if (!isRead) ...[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(
                                      right: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: isRead
                                          ? FontWeight.w500
                                          : FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSpacing.xxs),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.body,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isRead
                                          ? colors.onSurfaceVariant
                                          : colors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${item.category.label} • ${item.timeLabel}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: semantic.plumAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: IconButton(
                              onPressed: () => notifier.toggleRead(item.id),
                              tooltip: isRead
                                  ? 'Mark as unread'
                                  : 'Mark as read',
                              icon: Icon(
                                isRead
                                    ? Icons.mark_email_unread_outlined
                                    : Icons.done_rounded,
                                size: AppIconSize.sm,
                                color: isRead
                                    ? colors.outline
                                    : semantic.terracottaAccent,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
