import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/models/community_post.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable state for the Community feed.
@immutable
class CommunityState {
  const CommunityState({
    required this.posts,
    this.selectedCategory,
    this.likedPostIds = const {},
  });

  final List<CommunityPost> posts;
  final CommunityPostCategory? selectedCategory;
  final Set<String> likedPostIds;

  CommunityState copyWith({
    List<CommunityPost>? posts,
    CommunityPostCategory? selectedCategory,
    bool clearCategory = false,
    Set<String>? likedPostIds,
  }) {
    return CommunityState(
      posts: posts ?? this.posts,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      likedPostIds: likedPostIds ?? this.likedPostIds,
    );
  }
}

/// Manages likes, comments, filtering, and new posts in the community feed.
class CommunityNotifier extends Notifier<CommunityState> {
  @override
  CommunityState build() {
    return CommunityState(posts: CommunitySeedData.posts);
  }

  void selectCategory(CommunityPostCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void toggleLike(String postId) {
    final liked = Set<String>.from(state.likedPostIds);
    final isNowLiked = !liked.contains(postId);
    if (isNowLiked) {
      liked.add(postId);
    } else {
      liked.remove(postId);
    }

    final updatedPosts = [
      for (final post in state.posts)
        if (post.id == postId)
          post.copyWith(
            likeCount: isNowLiked ? post.likeCount + 1 : post.likeCount - 1,
          )
        else
          post,
    ];

    state = state.copyWith(posts: updatedPosts, likedPostIds: liked);
  }

  void addComment({
    required String postId,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final newComment = PostComment(
      id: 'comment_${DateTime.now().microsecondsSinceEpoch}',
      authorName: 'Greenora Grower',
      authorInitials: 'GG',
      text: trimmed,
      dateLabel: 'Just now',
    );

    final updatedPosts = [
      for (final post in state.posts)
        if (post.id == postId)
          post.copyWith(comments: [...post.comments, newComment])
        else
          post,
    ];

    state = state.copyWith(posts: updatedPosts);
  }

  void addPost({
    required String title,
    required String body,
    required CommunityPostCategory category,
    Uint8List? imageBytes,
    String? imageSemanticLabel,
  }) {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty || trimmedBody.isEmpty) return;

    final post = CommunityPost(
      id: 'post_${DateTime.now().microsecondsSinceEpoch}',
      authorName: 'Greenora Grower',
      authorRole: 'Community Member',
      authorInitials: 'GG',
      dateLabel: 'Just now',
      category: category,
      title: trimmedTitle,
      body: trimmedBody,
      likeCount: 0,
      comments: const [],
      imageBytes: imageBytes,
      imageSemanticLabel: imageSemanticLabel ?? trimmedTitle,
      isAnnouncement: category == CommunityPostCategory.announcement,
    );

    // Clear category filter so the newly published post is immediately visible.
    state = state.copyWith(
      posts: [post, ...state.posts],
      clearCategory: true,
    );
  }
}

final communityProvider = NotifierProvider<CommunityNotifier, CommunityState>(
  CommunityNotifier.new,
);

/// Filtered list of community posts matching the selected category.
final filteredCommunityPostsProvider = Provider<List<CommunityPost>>((ref) {
  final state = ref.watch(communityProvider);
  if (state.selectedCategory == null) {
    return state.posts;
  }
  return state.posts
      .where((post) => post.category == state.selectedCategory)
      .toList();
});

/// Rich seed posts and announcements for the Greenora Community feed.
abstract final class CommunitySeedData {
  static final List<CommunityPost> posts = [
    CommunityPost(
      id: 'post_announcement_1',
      authorName: 'Greenora Team',
      authorRole: 'Official Announcement',
      authorInitials: 'GT',
      dateLabel: 'Dec 31 • 9:00 AM',
      category: CommunityPostCategory.announcement,
      title: 'Weekend Winter Mulch & Compost Drop-Off',
      body:
          'Fresh screened compost is ready at Cedar Community Beds this Saturday from 8 AM to noon. Bring a reusable bucket or canvas tote and protect tender roots before the frost.',
      likeCount: 48,
      isAnnouncement: true,
      imageAsset: GardenImages.composting.assetPath,
      imageSemanticLabel: GardenImages.composting.semanticLabel,
      comments: const [
        PostComment(
          id: 'c_1',
          authorName: 'Elena Brooks',
          authorInitials: 'EB',
          text: 'Thank you! Bringing two totes for the courtyard rosemary beds.',
          dateLabel: '1h ago',
        ),
      ],
    ),
    CommunityPost(
      id: 'post_maya',
      authorName: 'Maya Lin',
      authorRole: 'Garden Host',
      authorInitials: 'ML',
      authorAvatarAsset: GardenImages.flowers.assetPath,
      dateLabel: '2h ago • Dec 31',
      category: CommunityPostCategory.swap,
      title: 'Heirloom Basil & Marigold Seed Swap',
      body:
          'We gathered extra sweet basil, lavender, and terracotta marigold seedlings after our morning garden day. Stop by the south cedar bed if you want a tray to bring home!',
      likeCount: 34,
      imageAsset: GardenImages.communityActivities.assetPath,
      imageSemanticLabel: GardenImages.communityActivities.semanticLabel,
      comments: const [
        PostComment(
          id: 'c_2',
          authorName: 'David Kim',
          authorInitials: 'DK',
          text: 'Saving a couple terracotta pots to trade with you!',
          dateLabel: '45m ago',
        ),
        PostComment(
          id: 'c_3',
          authorName: 'Priya Nair',
          authorInitials: 'PN',
          text: 'Those marigold cuttings bloomed beautifully last season.',
          dateLabel: '20m ago',
        ),
      ],
    ),
    CommunityPost(
      id: 'post_arjun',
      authorName: 'Arjun Patel',
      authorRole: 'Indoor Grower',
      authorInitials: 'AP',
      authorAvatarAsset: GardenImages.greenhouse.assetPath,
      dateLabel: '5h ago • Dec 31',
      category: CommunityPostCategory.planting,
      title: 'Switching Young Herbs to Matte Terracotta',
      body:
          'Breathable terracotta pots completely solved my soggy soil issues. Paired with an airy mix of compost and perlite, every seedling bounced back within a week.',
      likeCount: 27,
      imageAsset: GardenImages.planting.assetPath,
      imageSemanticLabel: GardenImages.planting.semanticLabel,
      comments: const [
        PostComment(
          id: 'c_4',
          authorName: 'Hannah Ortiz',
          authorInitials: 'HO',
          text: 'Pre-soaking new terracotta pots overnight helps too!',
          dateLabel: '3h ago',
        ),
      ],
    ),
    CommunityPost(
      id: 'post_sofia',
      authorName: 'Sofia Gomez',
      authorRole: 'Harvest Lead',
      authorInitials: 'SG',
      authorAvatarAsset: GardenImages.herbBeds.assetPath,
      dateLabel: 'Yesterday • Dec 30',
      category: CommunityPostCategory.harvest,
      title: 'First Basket from Heirloom Commons',
      body:
          'Grateful for everyone who watered during the dry stretch—carrots, radishes, kale, and sweet tomatoes came out crisp and full of flavor.',
      likeCount: 61,
      imageAsset: GardenImages.vegetables.assetPath,
      imageSemanticLabel: GardenImages.vegetables.semanticLabel,
      comments: const [],
    ),
    CommunityPost(
      id: 'post_priya',
      authorName: 'Priya Nair',
      authorRole: 'Pollinator Keeper',
      authorInitials: 'PN',
      authorAvatarAsset: GardenImages.organicGarden.assetPath,
      dateLabel: 'Dec 29 • 4:15 PM',
      category: CommunityPostCategory.tips,
      title: 'Golden Morning Watering Beats Midday Heat',
      body:
          'Watering near the soil line right after sunrise cuts evaporation and keeps petals dry through the afternoon breeze.',
      likeCount: 42,
      imageAsset: GardenImages.watering.assetPath,
      imageSemanticLabel: GardenImages.watering.semanticLabel,
      comments: const [
        PostComment(
          id: 'c_5',
          authorName: 'Owen Hayes',
          authorInitials: 'OH',
          text: 'That made a huge difference for our basil rows.',
          dateLabel: '1d ago',
        ),
      ],
    ),
  ];
}
