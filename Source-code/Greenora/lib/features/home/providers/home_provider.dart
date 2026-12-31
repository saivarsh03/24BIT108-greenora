import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/core/constants/asset_paths.dart';
import 'package:greenora/models/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable UI state for the Home dashboard.
@immutable
class HomeDashboardState {
  const HomeDashboardState({
    this.searchQuery = '',
    this.activeHeroIndex = 0,
    this.favoriteGardenIds = const {'garden_sunlit'},
    this.rsvpEventIds = const {},
    this.dismissedAnnouncementIds = const {},
  });

  final String searchQuery;
  final int activeHeroIndex;
  final Set<String> favoriteGardenIds;
  final Set<String> rsvpEventIds;
  final Set<String> dismissedAnnouncementIds;

  HomeDashboardState copyWith({
    String? searchQuery,
    int? activeHeroIndex,
    Set<String>? favoriteGardenIds,
    Set<String>? rsvpEventIds,
    Set<String>? dismissedAnnouncementIds,
  }) {
    return HomeDashboardState(
      searchQuery: searchQuery ?? this.searchQuery,
      activeHeroIndex: activeHeroIndex ?? this.activeHeroIndex,
      favoriteGardenIds: favoriteGardenIds ?? this.favoriteGardenIds,
      rsvpEventIds: rsvpEventIds ?? this.rsvpEventIds,
      dismissedAnnouncementIds:
          dismissedAnnouncementIds ?? this.dismissedAnnouncementIds,
    );
  }
}

/// Manages interactive Home dashboard state (search, favorites, RSVPs, alerts).
class HomeDashboardNotifier extends Notifier<HomeDashboardState> {
  @override
  HomeDashboardState build() => const HomeDashboardState();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }

  void setHeroIndex(int index) {
    state = state.copyWith(activeHeroIndex: index);
  }

  void toggleFavoriteGarden(String gardenId) {
    final next = Set<String>.from(state.favoriteGardenIds);
    if (!next.remove(gardenId)) {
      next.add(gardenId);
    }
    state = state.copyWith(favoriteGardenIds: next);
  }

  void toggleEventRsvp(String eventId) {
    final next = Set<String>.from(state.rsvpEventIds);
    if (!next.remove(eventId)) {
      next.add(eventId);
    }
    state = state.copyWith(rsvpEventIds: next);
  }

  void dismissAnnouncement(String announcementId) {
    final next = Set<String>.from(state.dismissedAnnouncementIds)
      ..add(announcementId);
    state = state.copyWith(dismissedAnnouncementIds: next);
  }

  void restoreAnnouncements() {
    state = state.copyWith(dismissedAnnouncementIds: const {});
  }
}

final homeDashboardProvider =
    NotifierProvider<HomeDashboardNotifier, HomeDashboardState>(
  HomeDashboardNotifier.new,
);

/// Curated seed content for the Home dashboard.
abstract final class HomeSeedData {
  static const List<HeroBannerItem> heroBanners = [
    HeroBannerItem(
      id: 'hero_terrace',
      eyebrow: 'SEASONAL SPOTLIGHT',
      title: 'Shape Your Calm\nTerracotta Oasis',
      subtitle: 'Sunlit courtyard layouts, watering rhythms, and hardy herbs.',
      ctaLabel: 'Explore Gardens',
      imageAsset: AssetPaths.heroTerrace,
      targetTabIndex: 1,
    ),
    HeroBannerItem(
      id: 'hero_greenhouse',
      eyebrow: 'INDOOR SANCTUARY',
      title: 'Morning Light &\nThriving Foliage',
      subtitle: 'Build a cozy shelf corner for pothos, ferns, and cuttings.',
      ctaLabel: 'Open Guides',
      imageAsset: AssetPaths.gardenGreenhouse,
      targetTabIndex: 3,
    ),
    HeroBannerItem(
      id: 'hero_community',
      eyebrow: 'NEIGHBORHOOD ROOTS',
      title: 'Grow Together\nThis Weekend',
      subtitle: 'Swap heirloom seeds and learn composting with local growers.',
      ctaLabel: 'Join Community',
      imageAsset: AssetPaths.gardenCommunity,
      targetTabIndex: 2,
    ),
  ];

  static const List<DashboardStat> stats = [
    DashboardStat(
      id: 'stat_plants',
      label: 'Plants Tracked',
      value: '24',
      trend: '+3 this month',
      icon: Icons.eco_rounded,
    ),
    DashboardStat(
      id: 'stat_gardens',
      label: 'Active Gardens',
      value: '4',
      trend: '2 balconies',
      icon: Icons.yard_rounded,
      usePlumAccent: true,
    ),
    DashboardStat(
      id: 'stat_streak',
      label: 'Care Streak',
      value: '18 d',
      trend: 'Personal best',
      icon: Icons.local_fire_department_rounded,
    ),
    DashboardStat(
      id: 'stat_events',
      label: 'Water Saved',
      value: '42 L',
      trend: 'Rain & mulch',
      icon: Icons.water_drop_rounded,
      usePlumAccent: true,
    ),
  ];

  static const List<QuickActionItem> quickActions = [
    QuickActionItem(
      id: 'qa_explore',
      label: 'Explore\nPlants',
      icon: Icons.explore_rounded,
      feedbackMessage: 'Opening Explore',
      targetTabIndex: 1,
    ),
    QuickActionItem(
      id: 'qa_swap',
      label: 'Plant\nSwap',
      icon: Icons.swap_horiz_rounded,
      feedbackMessage: 'Opening Community swaps',
      targetTabIndex: 2,
      usePlumAccent: true,
    ),
    QuickActionItem(
      id: 'qa_learn',
      label: 'Care\nGuides',
      icon: Icons.menu_book_rounded,
      feedbackMessage: 'Opening Learn guides',
      targetTabIndex: 3,
    ),
    QuickActionItem(
      id: 'qa_log',
      label: 'Log\nWatering',
      icon: Icons.water_drop_outlined,
      feedbackMessage: 'Watering session logged for today.',
      usePlumAccent: true,
    ),
  ];

  static const List<FeaturedGarden> featuredGardens = [
    FeaturedGarden(
      id: 'garden_sunlit',
      name: 'Sunlit Courtyard Terrace',
      location: 'South Aspect • Full Sun',
      category: 'Terrace',
      plantCount: 16,
      rating: 4.9,
      imageAsset: AssetPaths.heroTerrace,
    ),
    FeaturedGarden(
      id: 'garden_greenhouse',
      name: 'Warm Glasshouse Nook',
      location: 'Indoor • Morning Light',
      category: 'Indoor',
      plantCount: 22,
      rating: 4.8,
      imageAsset: AssetPaths.gardenGreenhouse,
    ),
    FeaturedGarden(
      id: 'garden_community',
      name: 'Cedar Herb & Lavender Beds',
      location: 'Community Plot • Zone 7',
      category: 'Herbs',
      plantCount: 31,
      rating: 4.9,
      imageAsset: AssetPaths.gardenCommunity,
    ),
  ];

  static const List<UpcomingEvent> upcomingEvents = [
    UpcomingEvent(
      id: 'event_terracotta',
      title: 'Terracotta Repotting Workshop',
      dateMonth: 'JAN',
      dateDay: '04',
      time: '10:00 AM',
      location: 'Botanical Courtyard Pavilion',
      spotsLeft: 6,
      category: 'Workshop',
    ),
    UpcomingEvent(
      id: 'event_swap',
      title: 'Winter Seed & Cutting Swap',
      dateMonth: 'JAN',
      dateDay: '11',
      time: '2:30 PM',
      location: 'Cedar Community Beds',
      spotsLeft: 14,
      category: 'Community',
    ),
    UpcomingEvent(
      id: 'event_compost',
      title: 'Apartment Composting Lab',
      dateMonth: 'JAN',
      dateDay: '18',
      time: '11:00 AM',
      location: 'Greenora Learning Studio',
      spotsLeft: 9,
      category: 'Learn',
    ),
  ];

  static const List<AnnouncementItem> announcements = [
    AnnouncementItem(
      id: 'ann_frost',
      tag: 'Seasonal Alert',
      title: 'Cooler nights ahead this weekend',
      message:
          'Move tender basil and young citrus pots indoors or add mulch before sunset.',
      timestamp: '2h ago',
      icon: Icons.thermostat_rounded,
      isHighlighted: true,
    ),
    AnnouncementItem(
      id: 'ann_compost',
      tag: 'Community',
      title: 'Fresh organic compost drop-off open',
      message:
          'Bring a reusable tote to Cedar Beds every Saturday from 8 AM to noon.',
      timestamp: 'Yesterday',
      icon: Icons.campaign_rounded,
    ),
  ];
}
