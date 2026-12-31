import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/models/garden_event.dart';
import 'package:material_ui/material_ui.dart';

/// Card displaying a gardening event with cover photo, date badge, time,
/// location, description, and status/RSVP action.
class EventCard extends StatelessWidget {
  const EventCard({
    required this.event,
    required this.isJoined,
    required this.onToggleRsvp,
    super.key,
  });

  final GardenEvent event;
  final bool isJoined;
  final VoidCallback onToggleRsvp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final spotsRemaining = (event.spotsLeft - (isJoined ? 1 : 0)).clamp(0, 999);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AppImage(
                  assetPath: event.imageAsset,
                  cacheWidth: 640,
                  semanticLabel: event.semanticLabel,
                  fallbackIcon: event.fallbackIcon,
                ),
              ),
              // Date badge
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest.withValues(alpha: 0.94),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.dateMonth,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: semantic.terracottaAccent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      Text(
                        event.dateDay,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                          height: 1.05,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Category or Completed pill
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: event.isCompleted
                        ? semantic.plumAccent
                        : colors.surfaceContainerLowest.withValues(alpha: 0.94),
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    event.isCompleted ? 'Completed' : event.category.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: event.isCompleted
                          ? AppColors.white
                          : colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: AppIconSize.xs,
                      color: semantic.terracottaAccent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        '${event.dateLabel} • ${event.timeRange}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: AppIconSize.xs,
                      color: semantic.plumAccent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        event.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  event.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      size: AppIconSize.xs,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        event.isCompleted
                            ? '${event.attendeesCount} growers attended'
                            : '$spotsRemaining spots left',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: event.isCompleted
                              ? semantic.plumAccent
                              : colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!event.isCompleted)
                      isJoined
                          ? OutlinedButton.icon(
                              onPressed: onToggleRsvp,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(104, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                side: BorderSide(color: semantic.plumAccent),
                                foregroundColor: semantic.plumAccent,
                              ),
                              icon: const Icon(Icons.check_rounded, size: 16),
                              label: const Text('Registered'),
                            )
                          : FilledButton(
                              onPressed: onToggleRsvp,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(96, 38),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                              ),
                              child: const Text('Register'),
                            ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
