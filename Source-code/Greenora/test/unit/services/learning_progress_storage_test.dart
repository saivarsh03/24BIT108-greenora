import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:greenora/services/local/learning_progress_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists step progress, completed topics, and bookmarks locally',
      () async {
    final container1 = ProviderContainer();
    final notifier1 = container1.read(learnProvider.notifier);
    await notifier1.hydrate();

    // Check off first step (1 of 3) — topic not yet complete.
    final finished1 = notifier1.toggleStep('topic_water_management', 0, 3);
    expect(finished1, isFalse);
    expect(
      container1.read(learnProvider).completedIds.contains('topic_water_management'),
      isFalse,
    );

    // Check off remaining 2 steps — auto-completes topic.
    notifier1.toggleStep('topic_water_management', 1, 3);
    final finished3 = notifier1.toggleStep('topic_water_management', 2, 3);
    expect(finished3, isTrue);

    notifier1.toggleBookmark('topic_composting');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container1.dispose();

    // Fresh container simulates app restart.
    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    await container2.read(learnProvider.notifier).hydrate();

    final restored = container2.read(learnProvider);
    expect(restored.completedIds, contains('topic_water_management'));
    expect(restored.completedStepsByTopic['topic_water_management'], {0, 1, 2});
    expect(restored.bookmarkedIds, contains('topic_composting'));
  });

  test('recovers safely from corrupted step progress JSON', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesLearningStorage.completedStepsKey: '{invalid-json',
    });

    const storage = SharedPreferencesLearningStorage();
    final snapshot = await storage.load();

    expect(snapshot.completedTopicIds, isEmpty);
    expect(snapshot.completedStepsByTopic, isEmpty);
  });
}
