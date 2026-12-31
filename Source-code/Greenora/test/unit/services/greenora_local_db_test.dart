import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme_provider.dart';
import 'package:greenora/features/community/providers/community_provider.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:greenora/features/profile/providers/profile_provider.dart';
import 'package:greenora/features/tracker/providers/tasks_provider.dart';
import 'package:greenora/models/community_post.dart';
import 'package:greenora/models/gardening_task_item.dart';
import 'package:greenora/services/local/greenora_local_db.dart';
import 'package:material_ui/material_ui.dart';

final _samplePng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  late Directory tempDir;
  late GreenoraLocalDb db;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('greenora_hive_test_');
    db = GreenoraLocalDb();
    await db.init(testDirectoryPath: tempDir.path);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('persists all Greenora domains in Hive CE across full DB restart',
      () async {
    expect(db.isInitialized, isTrue);

    // Session 1: write profile, gardens, favorites, post, like, comment,
    // learning progress, task, event registration, and theme mode.
    final c1 = ProviderContainer(
      overrides: [greenoraLocalDbProvider.overrideWithValue(db)],
    );

    c1.read(profileProvider.notifier).updateProfile(
          displayName: 'Nora Sage',
          bio: 'Rooftop herb grower',
          location: 'Portland, OR',
          gardenStyle: 'Terracotta Pots',
          avatarBytes: _samplePng,
        );

    c1.read(exploreProvider.notifier).toggleFavorite('garden_bloom_border');
    c1.read(exploreProvider.notifier).toggleJoinGarden('garden_neighbors_hub');

    c1.read(communityProvider.notifier).addPost(
          title: 'Hive Persisted Rosemary',
          body: 'Cuttings rooted cleanly over the weekend.',
          category: CommunityPostCategory.tips,
          imageBytes: _samplePng,
        );
    c1.read(communityProvider.notifier).toggleLike('post_announcement_1');
    c1.read(communityProvider.notifier).addComment(
          postId: 'post_announcement_1',
          text: 'Persisted comment from Hive!',
        );

    c1.read(learnProvider.notifier).toggleStep('topic_composting', 0, 3);
    c1.read(learnProvider.notifier).toggleStep('topic_composting', 1, 3);
    c1.read(learnProvider.notifier).toggleStep('topic_composting', 2, 3);
    c1.read(learnProvider.notifier).toggleBookmark('topic_organic');

    c1.read(tasksManagerProvider.notifier).addTask(
          title: 'Repot Mint Planter',
          description: 'Use fresh compost blend.',
          dueDate: DateTime(2027, 2, 1),
          category: GardeningTaskCategory.planting,
        );

    c1.read(eventsProvider.notifier).register('evt_compost_lab');
    c1.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);

    await Future<void>.delayed(const Duration(milliseconds: 80));
    c1.dispose();

    // Simulate full app restart by closing and reopening Hive boxes from disk.
    await db.close();
    final restartedDb = GreenoraLocalDb();
    await restartedDb.init(testDirectoryPath: tempDir.path);

    final c2 = ProviderContainer(
      overrides: [greenoraLocalDbProvider.overrideWithValue(restartedDb)],
    );
    addTearDown(() async {
      c2.dispose();
      await restartedDb.close();
    });

    await Future.wait([
      c2.read(profileProvider.notifier).hydrate(),
      c2.read(exploreProvider.notifier).hydrate(),
      c2.read(communityProvider.notifier).hydrate(),
      c2.read(learnProvider.notifier).hydrate(),
      c2.read(tasksManagerProvider.notifier).hydrate(),
      c2.read(eventsProvider.notifier).hydrate(),
    ]);

    // Verify every single domain survived restart.
    expect(c2.read(profileProvider).displayName, 'Nora Sage');
    expect(c2.read(profileProvider).avatarBytes, isNotNull);

    expect(
      c2.read(exploreProvider).favoriteIds,
      contains('garden_bloom_border'),
    );
    expect(
      c2.read(exploreProvider).joinedGardenIds,
      contains('garden_neighbors_hub'),
    );

    final posts = c2.read(communityProvider).posts;
    expect(posts.any((p) => p.title == 'Hive Persisted Rosemary'), isTrue);
    expect(
      posts.firstWhere((p) => p.title == 'Hive Persisted Rosemary').imageBytes,
      isNotNull,
    );
    expect(
      c2.read(communityProvider).likedPostIds,
      contains('post_announcement_1'),
    );
    expect(
      posts
          .firstWhere((p) => p.id == 'post_announcement_1')
          .comments
          .any((c) => c.text == 'Persisted comment from Hive!'),
      isTrue,
    );

    expect(
      c2.read(learnProvider).completedIds,
      contains('topic_composting'),
    );
    expect(
      c2.read(learnProvider).completedStepsByTopic['topic_composting'],
      {0, 1, 2},
    );
    expect(c2.read(learnProvider).bookmarkedIds, contains('topic_organic'));

    expect(
      c2.read(tasksManagerProvider).any((t) => t.title == 'Repot Mint Planter'),
      isTrue,
    );

    expect(
      c2.read(eventsProvider).rsvpEventIds,
      contains('evt_compost_lab'),
    );

    expect(c2.read(themeModeProvider), ThemeMode.dark);
  });
}
