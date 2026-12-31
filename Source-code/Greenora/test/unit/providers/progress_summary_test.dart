import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/features/learn/providers/learn_provider.dart';
import 'package:greenora/features/progress/providers/progress_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('progressSummaryProvider reflects joined gardens, lessons, and events',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final initial = container.read(progressSummaryProvider);
    expect(initial.joinedGardensCount, 0);
    expect(initial.completedLessonsCount, 0);
    expect(initial.registeredEventsCount, 0);
    expect(initial.overallProgress, greaterThan(0));

    container.read(exploreProvider.notifier).toggleJoinGarden('garden_sunlit');
    container.read(learnProvider.notifier).toggleCompleted('topic_beginner');
    container.read(eventsProvider.notifier).register('evt_repotting');

    final updated = container.read(progressSummaryProvider);
    expect(updated.joinedGardensCount, 1);
    expect(updated.completedLessonsCount, 1);
    expect(updated.registeredEventsCount, 1);
    expect(updated.overallProgress, greaterThan(initial.overallProgress));

    final unlockedIds = {
      for (final b in updated.achievements)
        if (b.unlocked) b.id,
    };
    expect(
      unlockedIds,
      containsAll([
        'ach_first_sprout',
        'ach_community_root',
        'ach_curious_grower',
        'ach_event_regular',
      ]),
    );
  });
}
