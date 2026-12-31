import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/events/providers/events_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('persists event registration and cancellation across sessions',
      () async {
    final container1 = ProviderContainer();
    final notifier1 = container1.read(eventsProvider.notifier);
    await notifier1.hydrate();

    notifier1.register('evt_repotting');
    notifier1.register('evt_seed_swap');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container1.dispose();

    // Fresh container simulates app restart.
    final container2 = ProviderContainer();
    await container2.read(eventsProvider.notifier).hydrate();
    expect(
      container2.read(eventsProvider).rsvpEventIds,
      containsAll(['evt_repotting', 'evt_seed_swap']),
    );
    expect(container2.read(registeredEventsProvider).length, 2);

    // Cancel one registration and verify persistence.
    container2.read(eventsProvider.notifier).cancelRegistration('evt_repotting');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container2.dispose();

    final container3 = ProviderContainer();
    addTearDown(container3.dispose);
    await container3.read(eventsProvider.notifier).hydrate();
    expect(container3.read(eventsProvider).rsvpEventIds, {'evt_seed_swap'});
    expect(container3.read(registeredEventsProvider).length, 1);
  });
}
