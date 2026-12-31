import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Community tab for plant swaps, local stories, and grower updates.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final Set<String> _likedPosts = {};

  static const List<_CommunityPost> _posts = [
    _CommunityPost(
      id: 'post_1',
      author: 'Maya Lin',
      topic: 'Seed Swap',
      summary: 'Sharing extra heirloom basil and marigold cuttings this weekend.',
      timeAgo: '2h ago',
    ),
    _CommunityPost(
      id: 'post_2',
      author: 'Arjun Patel',
      topic: 'Balcony Win',
      summary: 'Terracotta self-watering planters cut my summer watering in half.',
      timeAgo: '5h ago',
    ),
    _CommunityPost(
      id: 'post_3',
      author: 'Sofia Gomez',
      topic: 'Question',
      summary: 'Best low-light plants for a cozy north-facing hallway corner?',
      timeAgo: '1d ago',
    ),
  ];

  void _toggleLike(String id) {
    setState(() {
      if (_likedPosts.contains(id)) {
        _likedPosts.remove(id);
      } else {
        _likedPosts.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community'),
      ),
      body: ListView(
        key: const PageStorageKey<String>('community_scroll'),
        padding: AppSpacing.screenPadding,
        children: [
          Text(
            'Connect with local growers, share cuttings, and trade tips.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final post in _posts) ...[
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: semantic.plumContainer,
                          child: Icon(
                            Icons.person_outline_rounded,
                            size: AppIconSize.sm,
                            color: semantic.plumAccent,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.author,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                post.timeAgo,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(post.topic),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      post.summary,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _toggleLike(post.id),
                        icon: Icon(
                          _likedPosts.contains(post.id)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: AppIconSize.sm,
                          color: _likedPosts.contains(post.id)
                              ? colors.primary
                              : semantic.plumAccent,
                        ),
                        label: Text(
                          _likedPosts.contains(post.id) ? 'Appreciated' : 'Like',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _CommunityPost {
  const _CommunityPost({
    required this.id,
    required this.author,
    required this.topic,
    required this.summary,
    required this.timeAgo,
  });

  final String id;
  final String author;
  final String topic;
  final String summary;
  final String timeAgo;
}
