import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:greenora/app/router/app_routes.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/community/presentation/widgets/comments_bottom_sheet.dart';
import 'package:greenora/features/community/presentation/widgets/community_post_card.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/models/community_post.dart';
import 'package:material_ui/material_ui.dart';

/// Social-style community feed displaying gardening posts, pinned
/// announcements, avatars, author names, dates, photos, likes, and comments.
class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  void _openCommentsSheet(BuildContext context, String postId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CommentsBottomSheet(postId: postId),
    );
  }

  void _openCreatePost(BuildContext context) {
    context.push(AppRoutes.createPost);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(communityProvider);
    final notifier = ref.read(communityProvider.notifier);
    final posts = ref.watch(filteredCommunityPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
        actions: [
          IconButton(
            onPressed: () => _openCreatePost(context),
            tooltip: 'New post',
            icon: const Icon(Icons.edit_square),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'community_new_post_fab',
        onPressed: () => _openCreatePost(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Share'),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              key: const PageStorageKey<String>('community_feed_scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                96,
              ),
              children: [
                Text(
                  'Connect with local growers, announcements, and harvest stories.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),

                // Category filter chips
                SingleChildScrollView(
                  key: const PageStorageKey<String>('community_category_chips'),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: state.selectedCategory == null,
                        onSelected: (_) => notifier.selectCategory(null),
                      ),
                      for (final category in CommunityPostCategory.values) ...[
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

                if (posts.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          Text(
                            'No posts in this topic yet',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Start the conversation with your local garden group.',
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final post in posts) ...[
                    CommunityPostCard(
                      post: post,
                      isLiked: state.likedPostIds.contains(post.id),
                      onToggleLike: () => notifier.toggleLike(post.id),
                      onOpenComments: () =>
                          _openCommentsSheet(context, post.id),
                    ),
                    if (post != posts.last)
                      const SizedBox(height: AppSpacing.lg),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
