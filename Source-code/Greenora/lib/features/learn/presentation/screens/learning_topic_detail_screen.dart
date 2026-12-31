import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/layout/section_header.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Detailed topic screen showing cover photo, overview, step-by-step guide,
/// practical tips, bookmarking, and Mark as Completed toggle.
class LearningTopicDetailScreen extends ConsumerWidget {
  const LearningTopicDetailScreen({
    required this.topicId,
    super.key,
  });

  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = findLearningTopicById(topicId);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    if (topic == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Guide')),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: AppIconSize.hero,
                  color: semantic.plumAccent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Guide not found', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => context.pop(),
                  child: const Text('Back to Learning Hub'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final state = ref.watch(learnProvider);
    final notifier = ref.read(learnProvider.notifier);
    final isBookmarked = state.bookmarkedIds.contains(topic.id);
    final isCompleted = state.completedIds.contains(topic.id);
    final completedSteps =
        state.completedStepsByTopic[topic.id] ?? const <int>{};
    final doneStepCount = isCompleted
        ? topic.steps.length
        : completedSteps.length.clamp(0, topic.steps.length);
    final topicProgress = state.topicProgress(topic);
    final topicPercent = (topicProgress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(topic.category.label),
        actions: [
          IconButton(
            onPressed: () => notifier.toggleBookmark(topic.id),
            tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark guide',
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? colors.primary : colors.onSurface,
            ),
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
                ClipRRect(
                  borderRadius: AppRadius.xlAll,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: AppImage(
                      assetPath: topic.imageAsset,
                      semanticLabel: topic.semanticLabel,
                      fallbackIcon: topic.fallbackIcon,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        topic.category.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: semantic.plumContainer,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        topic.difficulty.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: semantic.plumAccent,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: AppIconSize.xs,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          topic.readTimeLabel,
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(topic.title, style: theme.textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.md),
                Text(topic.overview, style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xxl),

                const SectionHeader(
                  title: 'Step-by-Step Guide',
                  subtitle: 'Tap each step as you finish it',
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  color: colors.primaryContainer.withValues(alpha: 0.55),
                  child: Padding(
                    padding: AppSpacing.compactCardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '$doneStepCount of ${topic.steps.length} steps completed',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ),
                            Text(
                              '$topicPercent%',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: semantic.terracottaAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: AppRadius.pillAll,
                          child: LinearProgressIndicator(
                            value: topicProgress,
                            minHeight: 7,
                            backgroundColor: colors.surfaceContainerLowest,
                            color: isCompleted
                                ? semantic.plumAccent
                                : colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < topic.steps.length; i++) ...[
                  Builder(
                    builder: (context) {
                      final stepDone =
                          isCompleted || completedSteps.contains(i);
                      return Card(
                        child: InkWell(
                          onTap: () {
                            final finishedTopic = notifier.toggleStep(
                              topic.id,
                              i,
                              topic.steps.length,
                            );
                            if (finishedTopic) {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Completed "${topic.title}"!',
                                    ),
                                  ),
                                );
                            }
                          },
                          borderRadius: AppRadius.lgAll,
                          child: Padding(
                            padding: AppSpacing.cardPadding,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: stepDone
                                      ? semantic.plumAccent
                                      : colors.primaryContainer,
                                  child: stepDone
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: AppColors.white,
                                        )
                                      : Text(
                                          '${i + 1}',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: colors.onPrimaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        topic.steps[i].title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          decoration: stepDone
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        topic.steps[i].detail,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  stepDone
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: stepDone
                                      ? semantic.plumAccent
                                      : colors.outline,
                                  size: AppIconSize.sm,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (i < topic.steps.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.xxl),

                const SectionHeader(title: 'Quick Tips'),
                const SizedBox(height: AppSpacing.md),
                Card(
                  color: semantic.peachTint.withValues(alpha: 0.65),
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final tip in topic.tips) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                size: AppIconSize.sm,
                                color: semantic.terracottaAccent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (tip != topic.tips.last)
                            const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                SizedBox(
                  width: double.infinity,
                  child: isCompleted
                      ? OutlinedButton.icon(
                          onPressed: () => notifier.toggleCompleted(topic.id),
                          icon: Icon(
                            Icons.check_circle_rounded,
                            size: AppIconSize.sm,
                            color: semantic.plumAccent,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: semantic.plumAccent),
                            foregroundColor: semantic.plumAccent,
                          ),
                          label: const Text('Completed • Tap to Undo'),
                        )
                      : FilledButton.icon(
                          onPressed: () => notifier.toggleCompleted(topic.id),
                          icon: const Icon(
                            Icons.check_circle_outline_rounded,
                            size: AppIconSize.sm,
                          ),
                          label: const Text('Mark as Completed'),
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
