import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/models/garden_event.dart';
import 'package:greenora/services/local/event_registration_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable state for the Activities & Events screen.
@immutable
class EventsState {
  const EventsState({
    this.selectedCategory,
    this.rsvpEventIds = const {},
    this.isHydrated = false,
  });

  final GardenEventCategory? selectedCategory;
  final Set<String> rsvpEventIds;
  final bool isHydrated;

  EventsState copyWith({
    GardenEventCategory? selectedCategory,
    bool clearCategory = false,
    Set<String>? rsvpEventIds,
    bool? isHydrated,
  }) {
    return EventsState(
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      rsvpEventIds: rsvpEventIds ?? this.rsvpEventIds,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }
}

/// Manages category filtering, event registration/cancellation, and local
/// persistence for gardening events.
class EventsNotifier extends Notifier<EventsState> {
  late final EventRegistrationStorage _storage;

  @override
  EventsState build() {
    _storage = ref.watch(eventRegistrationStorageProvider);
    unawaited(hydrate());
    return const EventsState();
  }

  /// Restores persisted event registrations from local storage.
  Future<void> hydrate() async {
    final saved = await _storage.loadRegisteredEventIds();
    if (!ref.mounted) return;
    state = state.copyWith(
      rsvpEventIds: {...saved, ...state.rsvpEventIds},
      isHydrated: true,
    );
  }

  void selectCategory(GardenEventCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void register(String eventId) {
    final next = Set<String>.from(state.rsvpEventIds)..add(eventId);
    state = state.copyWith(rsvpEventIds: next);
    unawaited(_storage.saveRegisteredEventIds(next));
  }

  void cancelRegistration(String eventId) {
    final next = Set<String>.from(state.rsvpEventIds)..remove(eventId);
    state = state.copyWith(rsvpEventIds: next);
    unawaited(_storage.saveRegisteredEventIds(next));
  }

  void toggleRsvp(String eventId) {
    if (state.rsvpEventIds.contains(eventId)) {
      cancelRegistration(eventId);
    } else {
      register(eventId);
    }
  }
}

final eventsProvider = NotifierProvider<EventsNotifier, EventsState>(
  EventsNotifier.new,
);

/// Filtered upcoming events.
final upcomingEventsProvider = Provider<List<GardenEvent>>((ref) {
  final category = ref.watch(eventsProvider).selectedCategory;
  return EventsSeedData.events.where((event) {
    if (event.isCompleted) return false;
    return category == null || event.category == category;
  }).toList();
});

/// Registered upcoming events matching the active category filter.
final registeredEventsProvider = Provider<List<GardenEvent>>((ref) {
  final state = ref.watch(eventsProvider);
  return EventsSeedData.events.where((event) {
    if (event.isCompleted) return false;
    if (!state.rsvpEventIds.contains(event.id)) return false;
    return state.selectedCategory == null ||
        event.category == state.selectedCategory;
  }).toList();
});

/// Filtered completed events.
final completedEventsProvider = Provider<List<GardenEvent>>((ref) {
  final category = ref.watch(eventsProvider).selectedCategory;
  return EventsSeedData.events.where((event) {
    if (!event.isCompleted) return false;
    return category == null || event.category == category;
  }).toList();
});

/// Seeded upcoming and completed gardening events using bundled photography.
abstract final class EventsSeedData {
  static final List<GardenEvent> events = [
    GardenEvent(
      id: 'evt_repotting',
      title: 'Terracotta Repotting Workshop',
      description:
          'Bring a root-bound houseplant to learn airy soil blending, drainage tips, and gentle terracotta potting.',
      dateMonth: 'JAN',
      dateDay: '04',
      dateLabel: 'Jan 04, 2027',
      timeRange: '10:00 AM – 12:00 PM',
      location: 'Warm Glasshouse Nook, Artisan District',
      category: GardenEventCategory.workshop,
      imageAsset: GardenImages.planting.assetPath,
      semanticLabel: GardenImages.planting.semanticLabel,
      fallbackIcon: Icons.spa_rounded,
      isCompleted: false,
      spotsLeft: 6,
      attendeesCount: 18,
    ),
    GardenEvent(
      id: 'evt_seed_swap',
      title: 'Winter Seed & Cutting Swap',
      description:
          'Meet neighborhood growers to trade heirloom herb seeds, rooted pothos cuttings, and spare ceramic pots.',
      dateMonth: 'JAN',
      dateDay: '11',
      dateLabel: 'Jan 11, 2027',
      timeRange: '2:30 PM – 4:30 PM',
      location: 'Neighborhood Roots Collective, Old Mill Square',
      category: GardenEventCategory.community,
      imageAsset: GardenImages.communityActivities.assetPath,
      semanticLabel: GardenImages.communityActivities.semanticLabel,
      fallbackIcon: Icons.groups_rounded,
      isCompleted: false,
      spotsLeft: 14,
      attendeesCount: 26,
    ),
    GardenEvent(
      id: 'evt_compost_lab',
      title: 'Apartment Composting Lab',
      description:
          'Hands-on session covering 3:1 brown-to-green ratios, odor-free indoor bins, and sifting dark humus.',
      dateMonth: 'JAN',
      dateDay: '18',
      dateLabel: 'Jan 18, 2027',
      timeRange: '11:00 AM – 12:30 PM',
      location: 'EarthCycle Compost Garden, Greenway Trail',
      category: GardenEventCategory.learn,
      imageAsset: GardenImages.composting.assetPath,
      semanticLabel: GardenImages.composting.semanticLabel,
      fallbackIcon: Icons.recycling_rounded,
      isCompleted: false,
      spotsLeft: 9,
      attendeesCount: 15,
    ),
    GardenEvent(
      id: 'evt_watering_walk',
      title: 'Morning Watering & Mulch Walk',
      description:
          'Guided courtyard stroll exploring rainwater capture, terracotta moisture checks, and seasonal mulch care.',
      dateMonth: 'JAN',
      dateDay: '25',
      dateLabel: 'Jan 25, 2027',
      timeRange: '8:30 AM – 10:00 AM',
      location: 'Sunlit Courtyard Terrace, South Quarter',
      category: GardenEventCategory.planting,
      imageAsset: GardenImages.watering.assetPath,
      semanticLabel: GardenImages.watering.semanticLabel,
      fallbackIcon: Icons.water_drop_rounded,
      isCompleted: false,
      spotsLeft: 11,
      attendeesCount: 12,
    ),
    GardenEvent(
      id: 'evt_harvest_feast',
      title: 'Autumn Heirloom Harvest Share',
      description:
          'Community picking morning celebrating heirloom tomatoes, carrots, radishes, and shared veggie crates.',
      dateMonth: 'DEC',
      dateDay: '14',
      dateLabel: 'Dec 14, 2026',
      timeRange: '9:30 AM – 12:00 PM',
      location: 'Heirloom Harvest Commons, Meadow Park',
      category: GardenEventCategory.harvest,
      imageAsset: GardenImages.vegetables.assetPath,
      semanticLabel: GardenImages.vegetables.semanticLabel,
      fallbackIcon: Icons.eco_rounded,
      isCompleted: true,
      attendeesCount: 38,
    ),
    GardenEvent(
      id: 'evt_pollinator_border',
      title: 'Pollinator Bloom Planting Day',
      description:
          'Volunteers planted marigolds, cosmos, and lavender along the sunny border to welcome bees and butterflies.',
      dateMonth: 'DEC',
      dateDay: '06',
      dateLabel: 'Dec 06, 2026',
      timeRange: '1:00 PM – 3:30 PM',
      location: 'Marigold & Cosmos Walk, Hillcrest Ave',
      category: GardenEventCategory.planting,
      imageAsset: GardenImages.flowers.assetPath,
      semanticLabel: GardenImages.flowers.semanticLabel,
      fallbackIcon: Icons.local_florist_rounded,
      isCompleted: true,
      attendeesCount: 29,
    ),
    GardenEvent(
      id: 'evt_herb_circle',
      title: 'Culinary Herb Drying Circle',
      description:
          'Bundled homegrown rosemary, basil, and thyme stems for cozy winter tea blends and pantry jars.',
      dateMonth: 'NOV',
      dateDay: '22',
      dateLabel: 'Nov 22, 2026',
      timeRange: '3:00 PM – 4:30 PM',
      location: 'Cedar Herb & Lavender Beds, Riverside Lane',
      category: GardenEventCategory.workshop,
      imageAsset: GardenImages.herbBeds.assetPath,
      semanticLabel: GardenImages.herbBeds.semanticLabel,
      fallbackIcon: Icons.grass_rounded,
      isCompleted: true,
      attendeesCount: 22,
    ),
  ];
}
