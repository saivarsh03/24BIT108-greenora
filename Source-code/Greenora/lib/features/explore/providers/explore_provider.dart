import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/core/constants/asset_paths.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/models/garden.dart';
import 'package:greenora/services/local/gardens_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Immutable UI state for Explore Gardens.
@immutable
class ExploreState {
  const ExploreState({
    this.searchQuery = '',
    this.selectedCategory,
    this.sortOption = GardenSortOption.mostMembers,
    this.favoritesOnly = false,
    this.favoriteIds = const {'garden_sunlit'},
    this.joinedGardenIds = const {},
  });

  final String searchQuery;
  final GardenCategory? selectedCategory;
  final GardenSortOption sortOption;
  final bool favoritesOnly;
  final Set<String> favoriteIds;
  final Set<String> joinedGardenIds;

  ExploreState copyWith({
    String? searchQuery,
    GardenCategory? selectedCategory,
    bool clearCategory = false,
    GardenSortOption? sortOption,
    bool? favoritesOnly,
    Set<String>? favoriteIds,
    Set<String>? joinedGardenIds,
  }) {
    return ExploreState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      sortOption: sortOption ?? this.sortOption,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      joinedGardenIds: joinedGardenIds ?? this.joinedGardenIds,
    );
  }
}

/// Manages search, filtering, sorting, favorites, membership, and local DB
/// persistence in Explore.
class ExploreNotifier extends Notifier<ExploreState> {
  late final GardensStorage _storage;

  @override
  ExploreState build() {
    _storage = ref.watch(gardensStorageProvider);
    unawaited(hydrate());
    return const ExploreState();
  }

  /// Restores persisted favorite and joined garden IDs from local database.
  Future<void> hydrate() async {
    final snapshot = await _storage.load();
    if (!ref.mounted) return;
    state = state.copyWith(
      favoriteIds: snapshot.favoriteGardenIds ?? state.favoriteIds,
      joinedGardenIds: {...snapshot.joinedGardenIds, ...state.joinedGardenIds},
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }

  void selectCategory(GardenCategory? category) {
    if (category == null) {
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(selectedCategory: category);
    }
  }

  void setSortOption(GardenSortOption option) {
    state = state.copyWith(sortOption: option);
  }

  void toggleFavoritesOnly() {
    state = state.copyWith(favoritesOnly: !state.favoritesOnly);
  }

  void toggleFavorite(String gardenId) {
    final next = Set<String>.from(state.favoriteIds);
    if (!next.remove(gardenId)) {
      next.add(gardenId);
    }
    state = state.copyWith(favoriteIds: next);
    unawaited(_storage.saveFavorites(next));
  }

  void toggleJoinGarden(String gardenId) {
    final next = Set<String>.from(state.joinedGardenIds);
    if (!next.remove(gardenId)) {
      next.add(gardenId);
    }
    state = state.copyWith(joinedGardenIds: next);
    unawaited(_storage.saveJoined(next));
  }

  void resetFilters() {
    state = state.copyWith(
      searchQuery: '',
      clearCategory: true,
      favoritesOnly: false,
      sortOption: GardenSortOption.mostMembers,
    );
  }
}

final exploreProvider = NotifierProvider<ExploreNotifier, ExploreState>(
  ExploreNotifier.new,
);

/// Computes the filtered and sorted list of gardens from [exploreProvider].
final filteredGardensProvider = Provider<List<Garden>>((ref) {
  final state = ref.watch(exploreProvider);
  final query = state.searchQuery.trim().toLowerCase();

  final filtered = ExploreSeedData.gardens.where((garden) {
    if (state.favoritesOnly && !state.favoriteIds.contains(garden.id)) {
      return false;
    }
    if (state.selectedCategory != null &&
        garden.category != state.selectedCategory) {
      return false;
    }
    if (query.isEmpty) {
      return true;
    }
    return garden.name.toLowerCase().contains(query) ||
        garden.location.toLowerCase().contains(query) ||
        garden.address.toLowerCase().contains(query) ||
        garden.description.toLowerCase().contains(query) ||
        garden.category.label.toLowerCase().contains(query);
  }).toList();

  filtered.sort((a, b) {
    return switch (state.sortOption) {
      GardenSortOption.mostMembers =>
        _effectiveMembers(b, state.joinedGardenIds)
            .compareTo(_effectiveMembers(a, state.joinedGardenIds)),
      GardenSortOption.topRated => b.rating.compareTo(a.rating),
      GardenSortOption.newest =>
        b.establishedDate.compareTo(a.establishedDate),
      GardenSortOption.nameAZ => a.name.compareTo(b.name),
    };
  });

  return filtered;
});

int _effectiveMembers(Garden garden, Set<String> joinedIds) {
  return garden.memberCount + (joinedIds.contains(garden.id) ? 1 : 0);
}

/// Helper to look up a single garden by ID.
Garden? findGardenById(String id) {
  for (final garden in ExploreSeedData.gardens) {
    if (garden.id == id) return garden;
  }
  return null;
}

/// Curated seed garden listings using offline-bundled royalty-free images.
abstract final class ExploreSeedData {
  static final List<Garden> gardens = [
    Garden(
      id: 'garden_sunlit',
      name: 'Sunlit Courtyard Terrace',
      location: 'South Quarter • 0.8 km',
      address: '42 Terracotta Row, South Quarter, Portland, OR 97205',
      latitude: 45.5152,
      longitude: -122.6784,
      description:
          'Warm terracotta courtyard featuring olive trees, rosemary hedges, and calm seating nooks. Members share seasonal herbs, rainwater reservoirs, and relaxed weekend pruning mornings.',
      category: GardenCategory.organic,
      memberCount: 142,
      rating: 4.9,
      imageAsset: GardenImages.organicGarden.assetPath,
      galleryAssets: const [
        AssetPaths.heroTerrace,
        AssetPaths.watering,
        AssetPaths.planting,
        AssetPaths.flowers,
      ],
      semanticLabel: GardenImages.organicGarden.semanticLabel,
      fallbackIcon: GardenImages.organicGarden.fallbackIcon,
      openingHours: 'Daily • 7:00 AM – 7:00 PM',
      establishedDate: DateTime(2023, 5, 12),
      highlights: const ['Organic Soil', 'Terracotta Beds', 'Rainwater Catch'],
      facilities: const [
        GardenFacility(
          label: 'Rainwater Cistern',
          icon: Icons.water_drop_outlined,
        ),
        GardenFacility(
          label: 'Tool Shed',
          icon: Icons.handyman_outlined,
        ),
        GardenFacility(
          label: 'Shaded Seating',
          icon: Icons.chair_outlined,
        ),
        GardenFacility(
          label: 'Compost Bins',
          icon: Icons.recycling_rounded,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Morning Watering Circle',
          schedule: 'Saturdays • 8:00 AM',
          description: 'Group watering and soil-moisture check across beds.',
          icon: Icons.water_drop_rounded,
        ),
        GardenActivity(
          title: 'Herb Pruning & Tea',
          schedule: 'Sundays • 4:00 PM',
          description: 'Trim rosemary and mint, then share fresh herbal tea.',
          icon: Icons.local_cafe_outlined,
        ),
      ],
      sampleMembers: const ['Elena Brooks', 'Maya Lin', 'Noah Reed', 'Sora Ito'],
      organizer: 'Elena Brooks',
    ),
    Garden(
      id: 'garden_cedar_herbs',
      name: 'Cedar Herb & Lavender Beds',
      location: 'Riverside Lane • 1.2 km',
      address: '118 Riverside Lane, Pearl District, Portland, OR 97209',
      latitude: 45.5267,
      longitude: -122.6819,
      description:
          'Raised cedar beds bursting with culinary basil, mint, marigolds, and fragrant lavender. Designed for easy access and welcoming to first-time urban growers.',
      category: GardenCategory.herbs,
      memberCount: 98,
      rating: 4.8,
      imageAsset: GardenImages.herbBeds.assetPath,
      galleryAssets: const [
        AssetPaths.gardenCommunity,
        AssetPaths.flowers,
        AssetPaths.watering,
        AssetPaths.communityActivities,
      ],
      semanticLabel: GardenImages.herbBeds.semanticLabel,
      fallbackIcon: GardenImages.herbBeds.fallbackIcon,
      openingHours: 'Tue – Sun • 8:00 AM – 6:30 PM',
      establishedDate: DateTime(2024, 3, 4),
      highlights: const ['Herb Swaps', 'Pollinator Friendly', 'Wheelchair Path'],
      facilities: const [
        GardenFacility(
          label: 'Step-Free Paths',
          icon: Icons.accessible_rounded,
        ),
        GardenFacility(
          label: 'Drip Irrigation',
          icon: Icons.waves_rounded,
        ),
        GardenFacility(
          label: 'Seed Exchange Box',
          icon: Icons.inventory_2_outlined,
        ),
        GardenFacility(
          label: 'Wash Station',
          icon: Icons.clean_hands_outlined,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Culinary Herb Swap',
          schedule: '1st Saturday • 10:00 AM',
          description: 'Bring cuttings or pots to trade with fellow cooks.',
          icon: Icons.swap_horiz_rounded,
        ),
        GardenActivity(
          title: 'Lavender Drying Session',
          schedule: 'Wednesdays • 5:30 PM',
          description: 'Harvest and bundle stems for natural home sachets.',
          icon: Icons.spa_outlined,
        ),
      ],
      sampleMembers: const ['Maya Lin', 'Liam Vance', 'Amara Okafor'],
      organizer: 'Maya Lin',
    ),
    Garden(
      id: 'garden_greenhouse',
      name: 'Warm Glasshouse Nook',
      location: 'Artisan District • 1.6 km',
      address: '205 Kiln Street, Artisan District, Portland, OR 97214',
      latitude: 45.5122,
      longitude: -122.6587,
      description:
          'Sheltered indoor sanctuary filled with trailing pothos, ferns, and weekend repotting benches. Ideal for overwintering tender plants and swapping indoor cuttings.',
      category: GardenCategory.indoor,
      memberCount: 176,
      rating: 4.9,
      imageAsset: GardenImages.greenhouse.assetPath,
      galleryAssets: const [
        AssetPaths.gardenGreenhouse,
        AssetPaths.planting,
        AssetPaths.heroTerrace,
        AssetPaths.watering,
      ],
      semanticLabel: GardenImages.greenhouse.semanticLabel,
      fallbackIcon: GardenImages.greenhouse.fallbackIcon,
      openingHours: 'Wed – Sun • 9:00 AM – 5:30 PM',
      establishedDate: DateTime(2022, 9, 20),
      highlights: const ['Humidity Controlled', 'Cutting Bar', 'Tool Library'],
      facilities: const [
        GardenFacility(
          label: 'Heated Greenhouse',
          icon: Icons.thermostat_rounded,
        ),
        GardenFacility(
          label: 'Potting Benches',
          icon: Icons.table_restaurant_outlined,
        ),
        GardenFacility(
          label: 'Tool Library',
          icon: Icons.handyman_outlined,
        ),
        GardenFacility(
          label: 'Filtered Water',
          icon: Icons.water_drop_outlined,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Terracotta Repotting Lab',
          schedule: 'Saturdays • 1:00 PM',
          description: 'Mix airy soil blends and refresh root-bound houseplants.',
          icon: Icons.eco_outlined,
        ),
        GardenActivity(
          title: 'Propagation Bar',
          schedule: 'Thursdays • 6:00 PM',
          description: 'Learn node cutting and rooting tips with volunteers.',
          icon: Icons.content_cut_rounded,
        ),
      ],
      sampleMembers: const ['Arjun Patel', 'Chloe Park', 'Theo Grant', 'Zara Ali'],
      organizer: 'Arjun Patel',
    ),
    Garden(
      id: 'garden_harvest_plot',
      name: 'Heirloom Harvest Commons',
      location: 'Meadow Park • 2.1 km',
      address: '89 Meadow Park Way, Laurelhurst, Portland, OR 97232',
      latitude: 45.5221,
      longitude: -122.6262,
      description:
          'Shared vegetable garden cultivating heirloom tomatoes, sweet carrots, radishes, and leafy greens. Plots are tended cooperatively with a weekly harvest share.',
      category: GardenCategory.vegetables,
      memberCount: 215,
      rating: 4.7,
      imageAsset: GardenImages.vegetables.assetPath,
      galleryAssets: const [
        AssetPaths.vegetables,
        AssetPaths.composting,
        AssetPaths.communityActivities,
        AssetPaths.watering,
      ],
      semanticLabel: GardenImages.vegetables.semanticLabel,
      fallbackIcon: GardenImages.vegetables.fallbackIcon,
      openingHours: 'Daily • 6:30 AM – 8:00 PM',
      establishedDate: DateTime(2021, 4, 15),
      highlights: const ['Shared Harvest', 'Drip Irrigation', 'Seed Bank'],
      facilities: const [
        GardenFacility(
          label: 'Organic Soil Beds',
          icon: Icons.terrain_rounded,
        ),
        GardenFacility(
          label: 'Harvest Scales',
          icon: Icons.scale_outlined,
        ),
        GardenFacility(
          label: 'Drip Lines',
          icon: Icons.water_drop_outlined,
        ),
        GardenFacility(
          label: 'Bike Racks',
          icon: Icons.pedal_bike_rounded,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Sunday Harvest Share',
          schedule: 'Sundays • 9:30 AM',
          description: 'Pick ripe produce together and divide crates evenly.',
          icon: Icons.shopping_basket_outlined,
        ),
        GardenActivity(
          title: 'Seasonal Bed Prep',
          schedule: 'Bi-weekly • Sat 9 AM',
          description: 'Top-dress beds with compost and rotate vegetable rows.',
          icon: Icons.agriculture_outlined,
        ),
      ],
      sampleMembers: const ['Sofia Gomez', 'Owen Hayes', 'Rina Das', 'Ben Shaw'],
      organizer: 'Sofia Gomez',
    ),
    Garden(
      id: 'garden_bloom_border',
      name: 'Marigold & Cosmos Walk',
      location: 'Hillcrest Ave • 2.4 km',
      address: '310 Hillcrest Ave, Hawthorne, Portland, OR 97215',
      latitude: 45.5126,
      longitude: -122.6335,
      description:
          'Pollinator-first flower sanctuary overflowing with marigolds, cosmos, zinnias, and native bees. A favorite stop for calm morning walks and botanical sketching.',
      category: GardenCategory.flowers,
      memberCount: 84,
      rating: 4.8,
      imageAsset: GardenImages.flowers.assetPath,
      galleryAssets: const [
        AssetPaths.flowers,
        AssetPaths.gardenCommunity,
        AssetPaths.heroTerrace,
        AssetPaths.planting,
      ],
      semanticLabel: GardenImages.flowers.semanticLabel,
      fallbackIcon: GardenImages.flowers.fallbackIcon,
      openingHours: 'Daily • Sunrise – Sunset',
      establishedDate: DateTime(2025, 2, 10),
      highlights: const ['Native Blooms', 'Photo Walks', 'Bee Hotels'],
      facilities: const [
        GardenFacility(
          label: 'Pollinator Hotels',
          icon: Icons.bug_report_outlined,
        ),
        GardenFacility(
          label: 'Bench Alcoves',
          icon: Icons.chair_outlined,
        ),
        GardenFacility(
          label: 'Watering Cans',
          icon: Icons.water_drop_outlined,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Golden Hour Sketch Walk',
          schedule: 'Fridays • 5:00 PM',
          description: 'Quiet sketching and macro photography along bloom rows.',
          icon: Icons.brush_outlined,
        ),
        GardenActivity(
          title: 'Deadheading & Seed Save',
          schedule: 'Sundays • 11:00 AM',
          description: 'Collect marigold and cosmos seeds for spring sowing.',
          icon: Icons.local_florist_outlined,
        ),
      ],
      sampleMembers: const ['Priya Nair', 'Ella Ford', 'Leo Chen'],
      organizer: 'Priya Nair',
    ),
    Garden(
      id: 'garden_neighbors_hub',
      name: 'Neighborhood Roots Collective',
      location: 'Old Mill Square • 0.5 km',
      address: '15 Old Mill Square, Central Eastside, Portland, OR 97214',
      latitude: 45.5189,
      longitude: -122.6615,
      description:
          'Welcoming community plot hosting Saturday seedling swaps, composting labs, and family planting days. Open to absolute beginners and seasoned gardeners alike.',
      category: GardenCategory.community,
      memberCount: 264,
      rating: 5.0,
      imageAsset: GardenImages.communityActivities.assetPath,
      galleryAssets: const [
        AssetPaths.communityActivities,
        AssetPaths.planting,
        AssetPaths.vegetables,
        AssetPaths.composting,
      ],
      semanticLabel: GardenImages.communityActivities.semanticLabel,
      fallbackIcon: GardenImages.communityActivities.fallbackIcon,
      openingHours: 'Daily • 7:30 AM – 7:30 PM',
      establishedDate: DateTime(2025, 6, 1),
      highlights: const ['Weekly Swaps', 'Compost Drop-Off', 'Beginner Friendly'],
      facilities: const [
        GardenFacility(
          label: 'Workshop Pavilion',
          icon: Icons.roofing_rounded,
        ),
        GardenFacility(
          label: 'Compost Drop-Off',
          icon: Icons.recycling_rounded,
        ),
        GardenFacility(
          label: 'Kid-Friendly Beds',
          icon: Icons.family_restroom_rounded,
        ),
        GardenFacility(
          label: 'Tool Library',
          icon: Icons.handyman_outlined,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Seedling & Cutting Swap',
          schedule: 'Saturdays • 10:30 AM',
          description: 'Exchange extra starters, pots, and friendly advice.',
          icon: Icons.groups_rounded,
        ),
        GardenActivity(
          title: 'Family Planting Morning',
          schedule: '2nd Sunday • 9:00 AM',
          description: 'Hands-on potting beds for kids and new members.',
          icon: Icons.spa_rounded,
        ),
      ],
      sampleMembers: const ['David Kim', 'Grace Liu', 'Sam Torres', 'Nia Bell'],
      organizer: 'David Kim',
    ),
    Garden(
      id: 'garden_compost_circle',
      name: 'EarthCycle Compost Garden',
      location: 'Greenway Trail • 1.9 km',
      address: '540 Greenway Trail, Sellwood, Portland, OR 97202',
      latitude: 45.4651,
      longitude: -122.6532,
      description:
          'Educational organic garden teaching hot composting, living mulch, and zero-waste urban soil care. Volunteers receive finished compost for home planters.',
      category: GardenCategory.organic,
      memberCount: 112,
      rating: 4.6,
      imageAsset: GardenImages.composting.assetPath,
      galleryAssets: const [
        AssetPaths.composting,
        AssetPaths.vegetables,
        AssetPaths.planting,
        AssetPaths.watering,
      ],
      semanticLabel: GardenImages.composting.semanticLabel,
      fallbackIcon: GardenImages.composting.fallbackIcon,
      openingHours: 'Thu – Sun • 8:00 AM – 5:00 PM',
      establishedDate: DateTime(2024, 11, 8),
      highlights: const ['Free Mulch', 'Soil Testing', 'Hands-On Labs'],
      facilities: const [
        GardenFacility(
          label: '3-Bay Compost System',
          icon: Icons.recycling_rounded,
        ),
        GardenFacility(
          label: 'Sifting Screens',
          icon: Icons.grid_on_rounded,
        ),
        GardenFacility(
          label: 'Soil Test Bench',
          icon: Icons.science_outlined,
        ),
      ],
      activities: const [
        GardenActivity(
          title: 'Hot Compost Turning',
          schedule: 'Saturdays • 8:30 AM',
          description: 'Check pile temperatures and aerate active bays.',
          icon: Icons.thermostat_rounded,
        ),
        GardenActivity(
          title: 'Finished Humus Pickup',
          schedule: 'Sundays • 1:00 PM',
          description: 'Fill a reusable tote with screened organic compost.',
          icon: Icons.volunteer_activism_outlined,
        ),
      ],
      sampleMembers: const ['Hannah Ortiz', 'Caleb Ross', 'Mina Sato'],
      organizer: 'Hannah Ortiz',
    ),
  ];
}
