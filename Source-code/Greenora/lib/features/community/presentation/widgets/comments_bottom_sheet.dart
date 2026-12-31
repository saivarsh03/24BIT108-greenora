import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/models/community_post.dart';
import 'package:material_ui/material_ui.dart';

/// Modal bottom sheet displaying comments for a community post with live
/// creation, local comment deletion, and automatic persistence.
class CommentsBottomSheet extends ConsumerStatefulWidget {
  const CommentsBottomSheet({
    required this.postId,
    super.key,
  });

  final String postId;

  @override
  ConsumerState<CommentsBottomSheet> createState() =>
      _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends ConsumerState<CommentsBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  String? _validationError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _validationError = 'Write a comment before posting.');
      return;
    }
    setState(() => _validationError = null);
    ref
        .read(communityProvider.notifier)
        .addComment(postId: widget.postId, text: text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.appColors;
    final posts = ref.watch(communityProvider).posts;

    CommunityPost? post;
    for (final p in posts) {
      if (p.id == widget.postId) {
        post = p;
        break;
      }
    }

    if (post == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Comments (${post.comments.length})',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close comments',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (post.comments.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Center(
                    child: Text(
                      'Be the first to share a kind thought or tip.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: post.comments.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final comment = post!.comments[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: semantic.peachTint,
                            child: Text(
                              comment.authorInitials,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: semantic.terracottaAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Container(
                              padding: AppSpacing.compactCardPadding,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: AppRadius.mdAll,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          comment.authorName,
                                          style: theme.textTheme.labelLarge,
                                        ),
                                      ),
                                      Text(
                                        comment.dateLabel,
                                        style: theme.textTheme.labelSmall,
                                      ),
                                      if (comment.isLocal) ...[
                                        const SizedBox(width: AppSpacing.xs),
                                        IconButton(
                                          onPressed: () => ref
                                              .read(communityProvider.notifier)
                                              .deleteComment(
                                                postId: widget.postId,
                                                commentId: comment.id,
                                              ),
                                          tooltip: 'Delete comment',
                                          constraints: const BoxConstraints(
                                            minWidth: 28,
                                            minHeight: 28,
                                          ),
                                          padding: EdgeInsets.zero,
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            size: AppIconSize.xs,
                                            color: colors.error,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    comment.text,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onChanged: (_) {
                        if (_validationError != null) {
                          setState(() => _validationError = null);
                        }
                      },
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        hintText: 'Write a comment...',
                        errorText: _validationError,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: _submit,
                    tooltip: 'Post comment',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
