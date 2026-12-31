import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/layout/section_header.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:material_ui/material_ui.dart';

enum _SearchFilter { all, gardens, learning, posts }

/// Unified search screen querying gardens, learning topics, and community posts.
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  _SearchFilter _filter = _SearchFilter.all;

  static const List<String> _suggestions = [
    'Compost',
    'Basil',
    'Terracotta',
    'Watering',
    'Harvest',
    'Pollinator',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final query = _controller.text.trim().toLowerCase();
    final posts = ref.watch(communityProvider).posts;

    final matchedGardens = ExploreSeedData.gardens.where((g) {
      if (query.isEmpty) return false;
      return g.name.toLowerCase().contains(query) ||
          g.location.toLowerCase().contains(query) ||
          g.description.toLowerCase().contains(query) ||
          g.category.label.toLowerCase().contains(query);
    }).toList();

    final matchedTopics = LearnSeedData.topics.where((t) {
      if (query.isEmpty) return false;
      return t.title.toLowerCase().contains(query) ||
          t.summary.toLowerCase().contains(query) ||
          t.overview.toLowerCase().contains(query) ||
          t.category.label.toLowerCase().contains(query);
    }).toList();

    final matchedPosts = posts.where((p) {
      if (query.isEmpty) return false;
      return p.title.toLowerCase().contains(query) ||
          p.body.toLowerCase().contains(query) ||
          p.authorName.toLowerCase().contains(query) ||
          p.category.label.toLowerCase().contains(query);
    }).toList();

    final showGardens =
        _filter == _SearchFilter.all || _filter == _SearchFilter.gardens;
    final showTopics =
        _filter == _SearchFilter.all || _filter == _SearchFilter.learning;
    final showPosts =
        _filter == _SearchFilter.all || _filter == _SearchFilter.posts;

    final totalShown = (showGardens ? matchedGardens.length : 0) +
        (showTopics ? matchedTopics.length : 0) +
        (showPosts ? matchedPosts.length : 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Greenora'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                TextField(
                  controller: _controller,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search gardens, guides, or community posts...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _controller.clear();
                              setState(() {});
                            },
                            tooltip: 'Clear unified search',
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                if (query.isEmpty) ...[
                  Text('Popular Searches', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final suggestion in _suggestions)
                        ActionChip(
                          label: Text(suggestion),
                          onPressed: () {
                            _controller.text = suggestion;
                            _controller.selection = TextSelection.collapsed(
                              offset: suggestion.length,
                            );
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                ] else ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(
                            'All (${matchedGardens.length + matchedTopics.length + matchedPosts.length})',
                          ),
                          selected: _filter == _SearchFilter.all,
                          onSelected: (_) =>
                              setState(() => _filter = _SearchFilter.all),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text('Gardens (${matchedGardens.length})'),
                          selected: _filter == _SearchFilter.gardens,
                          onSelected: (_) =>
                              setState(() => _filter = _SearchFilter.gardens),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text('Learning (${matchedTopics.length})'),
                          selected: _filter == _SearchFilter.learning,
                          onSelected: (_) =>
                              setState(() => _filter = _SearchFilter.learning),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text('Posts (${matchedPosts.length})'),
                          selected: _filter == _SearchFilter.posts,
                          onSelected: (_) =>
                              setState(() => _filter = _SearchFilter.posts),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (totalShown == 0)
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
                              'No results for "$query"',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Try searching for compost, herbs, terracotta, or watering.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (showGardens && matchedGardens.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Gardens',
                      subtitle: '${matchedGardens.length} matches',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final garden in matchedGardens) ...[
                      Card(
                        child: ListTile(
                          onTap: () => context.push(
                            AppRoutes.gardenDetailPath(garden.id),
                          ),
                          leading: AppImage(
                            assetPath: garden.imageAsset,
                            width: 48,
                            height: 48,
                            cacheWidth: 160,
                            borderRadius: AppRadius.smAll,
                            semanticLabel: garden.semanticLabel,
                            fallbackIcon: garden.fallbackIcon,
                          ),
                          title: Text(
                            garden.name,
                            style: theme.textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            '${garden.category.label} • ${garden.location}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: colors.outline,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (showTopics && matchedTopics.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Learning Topics',
                      subtitle: '${matchedTopics.length} matches',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final topic in matchedTopics) ...[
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
                            '${topic.category.label} • ${topic.readTimeLabel}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: colors.outline,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (showPosts && matchedPosts.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Community Posts',
                      subtitle: '${matchedPosts.length} matches',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final post in matchedPosts) ...[
                      Card(
                        child: ListTile(
                          onTap: () => context.go(AppRoutes.community),
                          leading: CircleAvatar(
                            backgroundColor: semantic.plumContainer,
                            child: Icon(
                              post.isAnnouncement
                                  ? Icons.campaign_rounded
                                  : Icons.groups_rounded,
                              size: AppIconSize.sm,
                              color: semantic.plumAccent,
                            ),
                          ),
                          title: Text(
                            post.title,
                            style: theme.textTheme.titleSmall,
                          ),
                          subtitle: Text(
                            '${post.authorName} • ${post.dateLabel}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: colors.outline,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
