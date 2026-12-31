import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/learn/presentation/widgets/learning_topic_card.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:greenora/models/learning_topic.dart';
import 'package:material_ui/material_ui.dart';

/// Learning Hub screen spanning Beginner Gardening, Organic Gardening,
/// Composting, Plant Care, Water Management, and Sustainable Gardening.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(learnProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final state = ref.watch(learnProvider);
    final notifier = ref.read(learnProvider.notifier);
    final topics = ref.watch(filteredLearningTopicsProvider);
    final totalTopics = LearnSeedData.topics.length;
    final completedCount = state.completedIds.length;
    final progress = totalTopics == 0 ? 0.0 : completedCount / totalTopics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Hub'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: ListView(
              key: const PageStorageKey<String>('learning_hub_scroll'),
              padding: AppSpacing.screenPadding,
              children: [
                Text(
                  'Practical guides to grow confidently, organically, and sustainably.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),

                // Progress card
                Card(
                  color: colors.primaryContainer.withValues(alpha: 0.65),
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLowest,
                                borderRadius: AppRadius.smAll,
                              ),
                              child: Icon(
                                Icons.menu_book_rounded,
                                size: AppIconSize.sm,
                                color: semantic.terracottaAccent,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your Learning Progress',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: colors.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    '$completedCount of $totalTopics guides completed • ${state.totalCompletedSteps}/${state.totalStepsCount} steps',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: semantic.terracottaAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ClipRRect(
                          borderRadius: AppRadius.pillAll,
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: colors.surfaceContainerLowest,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: notifier.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search guides, compost, watering, herbs...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: state.searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.clearSearch();
                            },
                            tooltip: 'Clear learning search',
                            icon: const Icon(
                              Icons.close_rounded,
                              size: AppIconSize.sm,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Category filter chips + Saved toggle
                SingleChildScrollView(
                  key: const PageStorageKey<String>('learn_category_chips'),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        avatar: Icon(
                          state.savedOnly
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: AppIconSize.xs,
                          color: state.savedOnly
                              ? colors.onPrimaryContainer
                              : colors.primary,
                        ),
                        label: Text('Saved (${state.bookmarkedIds.length})'),
                        selected: state.savedOnly,
                        onSelected: (_) => notifier.toggleSavedOnly(),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        label: const Text('All'),
                        selected: state.selectedCategory == null,
                        onSelected: (_) => notifier.selectCategory(null),
                      ),
                      for (final category in LearningCategory.values) ...[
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

                if (topics.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: AppIconSize.xl,
                            color: semantic.plumAccent,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'No learning guides match',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Try another topic or reset your filters.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.resetFilters();
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= 700) {
                        const spacing = AppSpacing.lg;
                        final columns = constraints.maxWidth >= 1020 ? 3 : 2;
                        final cardWidth =
                            (constraints.maxWidth - spacing * (columns - 1)) /
                                columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final topic in topics)
                              SizedBox(
                                width: cardWidth,
                                child: LearningTopicCard(
                                  topic: topic,
                                  isBookmarked:
                                      state.bookmarkedIds.contains(topic.id),
                                  isCompleted:
                                      state.completedIds.contains(topic.id),
                                  completedSteps:
                                      state.completedIds.contains(topic.id)
                                          ? topic.steps.length
                                          : state.completedStepsCount(topic.id),
                                  progress: state.topicProgress(topic),
                                  onToggleBookmark: () =>
                                      notifier.toggleBookmark(topic.id),
                                  onTap: () => context.push(
                                    AppRoutes.learningTopicPath(topic.id),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          for (final topic in topics) ...[
                            LearningTopicCard(
                              topic: topic,
                              isBookmarked:
                                  state.bookmarkedIds.contains(topic.id),
                              isCompleted:
                                  state.completedIds.contains(topic.id),
                              completedSteps:
                                  state.completedIds.contains(topic.id)
                                      ? topic.steps.length
                                      : state.completedStepsCount(topic.id),
                              progress: state.topicProgress(topic),
                              onToggleBookmark: () =>
                                  notifier.toggleBookmark(topic.id),
                              onTap: () => context.push(
                                AppRoutes.learningTopicPath(topic.id),
                              ),
                            ),
                            if (topic != topics.last)
                              const SizedBox(height: AppSpacing.lg),
                          ],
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
