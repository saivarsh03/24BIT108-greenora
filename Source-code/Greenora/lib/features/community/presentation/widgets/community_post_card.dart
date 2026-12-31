import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:greenora/models/community_post.dart';
import 'package:material_ui/material_ui.dart';

/// Social-style card for gardening posts and pinned announcements.
class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({
    required this.post,
    required this.isLiked,
    required this.onToggleLike,
    required this.onOpenComments,
    super.key,
  });

  final CommunityPost post;
  final bool isLiked;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenComments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;

    final cardColor = post.isAnnouncement
        ? colors.primaryContainer.withValues(alpha: 0.42)
        : theme.cardTheme.color;

    return Card(
      color: cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: avatar, author name, role/date, category chip
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                _AuthorAvatar(
                  initials: post.authorInitials,
                  assetPath: post.authorAvatarAsset,
                  isAnnouncement: post.isAnnouncement,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${post.authorRole} • ${post.dateLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: post.isAnnouncement
                          ? semantic.terracottaAccent
                          : semantic.plumContainer,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (post.isAnnouncement) ...[
                          const Icon(
                            Icons.campaign_rounded,
                            size: 13,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: AppSpacing.xxs),
                        ],
                        Flexible(
                          child: Text(
                            post.category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: post.isAnnouncement
                                  ? AppColors.white
                                  : semantic.plumAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Post image (device-picked bytes or bundled asset)
          if (post.imageBytes != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.memory(
                post.imageBytes!,
                fit: BoxFit.cover,
                semanticLabel: post.imageSemanticLabel ?? post.title,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: semantic.peachTint,
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: AppIconSize.xl,
                    color: semantic.terracottaAccent,
                  ),
                ),
              ),
            )
          else if (post.imageAsset != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: AppImage(
                assetPath: post.imageAsset,
                cacheWidth: 720,
                semanticLabel: post.imageSemanticLabel ?? post.title,
                fallbackIcon: post.isAnnouncement
                    ? Icons.campaign_rounded
                    : Icons.eco_rounded,
              ),
            ),

          // Post title & body
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(post.body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),

          const Divider(height: 1),

          // Actions bar: like count & comments button
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                TextButton.icon(
                  onPressed: onToggleLike,
                  icon: Icon(
                    isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: AppIconSize.sm,
                    color: isLiked ? colors.primary : colors.onSurfaceVariant,
                  ),
                  label: Text(
                    '${post.likeCount} ${post.likeCount == 1 ? 'Like' : 'Likes'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isLiked ? colors.primary : colors.onSurface,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onOpenComments,
                  icon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: AppIconSize.sm,
                    color: semantic.plumAccent,
                  ),
                  label: Text(
                    '${post.comments.length} ${post.comments.length == 1 ? 'Comment' : 'Comments'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({
    required this.initials,
    required this.isAnnouncement,
    this.assetPath,
  });

  final String initials;
  final bool isAnnouncement;
  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final semantic = context.appColors;

    if (assetPath != null) {
      return ClipOval(
        child: AppImage(
          assetPath: assetPath,
          width: 44,
          height: 44,
          cacheWidth: 140,
          semanticLabel: 'Author avatar',
          fallbackIcon: Icons.person_rounded,
        ),
      );
    }

    return CircleAvatar(
      radius: 22,
      backgroundColor: isAnnouncement
          ? semantic.terracottaAccent
          : semantic.plumContainer,
      child: isAnnouncement
          ? const Icon(
              Icons.eco_rounded,
              size: AppIconSize.sm,
              color: AppColors.white,
            )
          : Text(
              initials,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: semantic.plumAccent,
                    fontWeight: FontWeight.w700,
                  ),
            ),
    );
  }
}
