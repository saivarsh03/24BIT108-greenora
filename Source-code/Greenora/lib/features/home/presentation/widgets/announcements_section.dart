import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Seasonal alerts and community announcements section with dismiss controls.
class AnnouncementsSection extends StatelessWidget {
  const AnnouncementsSection({
    required this.announcements,
    required this.hasDismissed,
    required this.onDismiss,
    required this.onRestore,
    super.key,
  });

  final List<AnnouncementItem> announcements;
  final bool hasDismissed;
  final ValueChanged<String> onDismiss;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    if (announcements.isEmpty) {
      return Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: semantic.terracottaAccent,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  hasDismissed
                      ? 'All announcements cleared.'
                      : 'No announcements match your search.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              if (hasDismissed)
                TextButton(
                  onPressed: onRestore,
                  child: const Text('Restore'),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final item in announcements) ...[
          Card(
            color: item.isHighlighted
                ? colors.primaryContainer.withValues(alpha: 0.55)
                : theme.cardTheme.color,
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.isHighlighted
                          ? colors.surfaceContainerLowest
                          : semantic.plumContainer,
                      borderRadius: AppRadius.smAll,
                    ),
                    child: Icon(
                      item.icon,
                      size: AppIconSize.sm,
                      color: item.isHighlighted
                          ? semantic.terracottaAccent
                          : semantic.plumAccent,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.sm,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: item.isHighlighted
                                    ? semantic.terracottaAccent
                                    : semantic.plumContainer,
                                borderRadius: AppRadius.pillAll,
                              ),
                              child: Text(
                                item.tag,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: item.isHighlighted
                                      ? AppColors.white
                                      : semantic.plumAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              item.timestamp,
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.title,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.message,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => onDismiss(item.id),
                    tooltip: 'Dismiss ${item.title}',
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.close_rounded,
                      size: AppIconSize.xs,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (item != announcements.last)
            const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
