import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LearnState progress edge cases', () {
    test('calculates partial, complete, and undone step progress accurately', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final topic = findLearningTopicById('topic_composting')!;
      final notifier = container.read(learnProvider.notifier);

      expect(container.read(learnProvider).topicProgress(topic), 0.0);

      // Step 1 of 3
      final done1 = notifier.toggleStep(topic.id, 0, topic.steps.length);
      expect(done1, isFalse);
      expect(
        container.read(learnProvider).topicProgress(topic),
        closeTo(1 / 3, 0.001),
      );

      // Undo step 1 -> back to 0%
      notifier.toggleStep(topic.id, 0, topic.steps.length);
      expect(container.read(learnProvider).topicProgress(topic), 0.0);

      // Mark full topic completed -> 100%, then undo -> 0%
      notifier.toggleCompleted(topic.id);
      expect(container.read(learnProvider).completedIds, contains(topic.id));
      expect(container.read(learnProvider).topicProgress(topic), 1.0);

      notifier.toggleCompleted(topic.id);
      expect(
        container.read(learnProvider).completedIds.contains(topic.id),
        isFalse,
      );
      expect(container.read(learnProvider).topicProgress(topic), 0.0);
    });

    test('findLearningTopicById returns null for unknown guide ID', () {
      expect(findLearningTopicById('missing_topic'), isNull);
    });
  });
}
