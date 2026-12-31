import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/services/local/community_interactions_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists like/unlike and comments across fresh ProviderContainers',
      () async {
    // Session 1: like a post and add a comment.
    final container1 = ProviderContainer();
    final notifier1 = container1.read(communityProvider.notifier);
    await notifier1.hydrate();

    final initialLikes = container1
        .read(communityProvider)
        .posts
        .firstWhere((p) => p.id == 'post_announcement_1')
        .likeCount;

    notifier1.toggleLike('post_announcement_1');
    notifier1.addComment(
      postId: 'post_announcement_1',
      text: 'Bringing extra trowels!',
    );

    // Allow unawaited writes to complete.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container1.dispose();

    // Session 2: fresh container hydrates persisted likes and comments.
    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    await container2.read(communityProvider.notifier).hydrate();

    final post = container2
        .read(communityProvider)
        .posts
        .firstWhere((p) => p.id == 'post_announcement_1');

    expect(
      container2.read(communityProvider).likedPostIds,
      contains('post_announcement_1'),
    );
    expect(post.likeCount, initialLikes + 1);
    expect(
      post.comments.any((c) => c.text == 'Bringing extra trowels!'),
      isTrue,
    );

    // Delete the persisted local comment and confirm it stays gone.
    final localComment =
        post.comments.firstWhere((c) => c.text == 'Bringing extra trowels!');
    container2.read(communityProvider.notifier).deleteComment(
          postId: 'post_announcement_1',
          commentId: localComment.id,
        );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final container3 = ProviderContainer();
    addTearDown(container3.dispose);
    await container3.read(communityProvider.notifier).hydrate();

    final reloaded = container3
        .read(communityProvider)
        .posts
        .firstWhere((p) => p.id == 'post_announcement_1');
    expect(
      reloaded.comments.any((c) => c.text == 'Bringing extra trowels!'),
      isFalse,
    );
  });

  test('recovers cleanly from corrupted stored JSON comments', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesCommunityStorage.commentsKey: '{not-valid-json',
    });

    const storage = SharedPreferencesCommunityStorage();
    final snapshot = await storage.load();

    expect(snapshot.likedPostIds, isEmpty);
    expect(snapshot.commentsByPostId, isEmpty);
  });
}
