import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/models/learning_topic.dart';
import 'package:material_ui/material_ui.dart';

/// Attractive learning card showing image, category, difficulty, description,
/// read time, bookmark toggle, and completion indicator.
class LearningTopicCard extends StatelessWidget {
  const LearningTopicCard({
    required this.topic,
    required this.isBookmarked,
    required this.isCompleted,
    required this.completedSteps,
    required this.progress,
    required this.onTap,
    required this.onToggleBookmark,
    super.key,
  });

  final LearningTopic topic;
  final bool isBookmarked;
  final bool isCompleted;
  final int completedSteps;
  final double progress;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: AppImage(
                    assetPath: topic.imageAsset,
                    cacheWidth: 640,
                    semanticLabel: topic.semanticLabel,
                    fallbackIcon: topic.fallbackIcon,
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color:
                          colors.surfaceContainerLowest.withValues(alpha: 0.94),
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          topic.category.icon,
                          size: 13,
                          color: semantic.terracottaAccent,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          topic.category.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isCompleted)
                  Positioned(
                    bottom: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: semantic.plumAccent,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            'Completed',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: IconButton(
                    onPressed: onToggleBookmark,
                    tooltip: isBookmarked
                        ? 'Remove bookmark for ${topic.title}'
                        : 'Bookmark ${topic.title}',
                    style: IconButton.styleFrom(
                      backgroundColor:
                          colors.surfaceContainerLowest.withValues(alpha: 0.92),
                      minimumSize: const Size(38, 38),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: AppIconSize.sm,
                      color: isBookmarked ? colors.primary : colors.onSurface,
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
                  Row(
                    children: [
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
                          topic.difficulty.label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.plumAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        topic.readTimeLabel,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    topic.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    topic.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (completedSteps > 0 || isCompleted) ...[
                    Row(
                      children: [
                        Text(
                          isCompleted
                              ? '${topic.steps.length}/${topic.steps.length} steps • 100%'
                              : '$completedSteps/${topic.steps.length} steps • ${(progress * 100).round()}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.plumAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: AppRadius.pillAll,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: colors.primaryContainer,
                        color: isCompleted ? semantic.plumAccent : colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: [
                      Text(
                        isCompleted
                            ? 'Review guide'
                            : (completedSteps > 0
                                ? 'Continue guide'
                                : 'Read guide'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: semantic.terracottaAccent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: AppIconSize.xs,
                        color: semantic.terracottaAccent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
