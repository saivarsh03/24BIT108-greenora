import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/models/garden.dart';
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

/// Manages search, filtering, sorting, favorites, and membership in Explore.
class ExploreNotifier extends Notifier<ExploreState> {
  @override
  ExploreState build() => const ExploreState();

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
  }

  void toggleJoinGarden(String gardenId) {
    final next = Set<String>.from(state.joinedGardenIds);
    if (!next.remove(gardenId)) {
      next.add(gardenId);
    }
    state = state.copyWith(joinedGardenIds: next);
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
      description:
          'Warm terracotta courtyard featuring olive trees, rosemary hedges, and calm seating nooks.',
      category: GardenCategory.organic,
      memberCount: 142,
      rating: 4.9,
      imageAsset: GardenImages.organicGarden.assetPath,
      semanticLabel: GardenImages.organicGarden.semanticLabel,
      fallbackIcon: GardenImages.organicGarden.fallbackIcon,
      openingHours: 'Daily • 7:00 AM – 7:00 PM',
      establishedDate: DateTime(2023, 5, 12),
      highlights: const ['Organic Soil', 'Terracotta Beds', 'Rainwater Catch'],
      organizer: 'Elena Brooks',
    ),
    Garden(
      id: 'garden_cedar_herbs',
      name: 'Cedar Herb & Lavender Beds',
      location: 'Riverside Lane • 1.2 km',
      description:
          'Raised cedar beds bursting with culinary basil, mint, marigolds, and fragrant lavender.',
      category: GardenCategory.herbs,
      memberCount: 98,
      rating: 4.8,
      imageAsset: GardenImages.herbBeds.assetPath,
      semanticLabel: GardenImages.herbBeds.semanticLabel,
      fallbackIcon: GardenImages.herbBeds.fallbackIcon,
      openingHours: 'Tue – Sun • 8:00 AM – 6:30 PM',
      establishedDate: DateTime(2024, 3, 4),
      highlights: const ['Herb Swaps', 'Pollinator Friendly', 'Wheelchair Path'],
      organizer: 'Maya Lin',
    ),
    Garden(
      id: 'garden_greenhouse',
      name: 'Warm Glasshouse Nook',
      location: 'Artisan District • 1.6 km',
      description:
          'Sheltered indoor sanctuary filled with trailing pothos, ferns, and weekend repotting benches.',
      category: GardenCategory.indoor,
      memberCount: 176,
      rating: 4.9,
      imageAsset: GardenImages.greenhouse.assetPath,
      semanticLabel: GardenImages.greenhouse.semanticLabel,
      fallbackIcon: GardenImages.greenhouse.fallbackIcon,
      openingHours: 'Wed – Sun • 9:00 AM – 5:30 PM',
      establishedDate: DateTime(2022, 9, 20),
      highlights: const ['Humidity Controlled', 'Cutting Bar', 'Tool Library'],
      organizer: 'Arjun Patel',
    ),
    Garden(
      id: 'garden_harvest_plot',
      name: 'Heirloom Harvest Commons',
      location: 'Meadow Park • 2.1 km',
      description:
          'Shared vegetable garden cultivating heirloom tomatoes, sweet carrots, radishes, and leafy greens.',
      category: GardenCategory.vegetables,
      memberCount: 215,
      rating: 4.7,
      imageAsset: GardenImages.vegetables.assetPath,
      semanticLabel: GardenImages.vegetables.semanticLabel,
      fallbackIcon: GardenImages.vegetables.fallbackIcon,
      openingHours: 'Daily • 6:30 AM – 8:00 PM',
      establishedDate: DateTime(2021, 4, 15),
      highlights: const ['Shared Harvest', 'Drip Irrigation', 'Seed Bank'],
      organizer: 'Sofia Gomez',
    ),
    Garden(
      id: 'garden_bloom_border',
      name: 'Marigold & Cosmos Walk',
      location: 'Hillcrest Ave • 2.4 km',
      description:
          'Pollinator-first flower sanctuary overflowing with marigolds, cosmos, zinnias, and native bees.',
      category: GardenCategory.flowers,
      memberCount: 84,
      rating: 4.8,
      imageAsset: GardenImages.flowers.assetPath,
      semanticLabel: GardenImages.flowers.semanticLabel,
      fallbackIcon: GardenImages.flowers.fallbackIcon,
      openingHours: 'Daily • Sunrise – Sunset',
      establishedDate: DateTime(2025, 2, 10),
      highlights: const ['Native Blooms', 'Photo Walks', 'Bee Hotels'],
      organizer: 'Priya Nair',
    ),
    Garden(
      id: 'garden_neighbors_hub',
      name: 'Neighborhood Roots Collective',
      location: 'Old Mill Square • 0.5 km',
      description:
          'Welcoming community plot hosting Saturday seedling swaps, composting labs, and family planting days.',
      category: GardenCategory.community,
      memberCount: 264,
      rating: 5.0,
      imageAsset: GardenImages.communityActivities.assetPath,
      semanticLabel: GardenImages.communityActivities.semanticLabel,
      fallbackIcon: GardenImages.communityActivities.fallbackIcon,
      openingHours: 'Daily • 7:30 AM – 7:30 PM',
      establishedDate: DateTime(2025, 6, 1),
      highlights: const ['Weekly Swaps', 'Compost Drop-Off', 'Beginner Friendly'],
      organizer: 'David Kim',
    ),
    Garden(
      id: 'garden_compost_circle',
      name: 'EarthCycle Compost Garden',
      location: 'Greenway Trail • 1.9 km',
      description:
          'Educational organic garden teaching hot composting, living mulch, and zero-waste urban soil care.',
      category: GardenCategory.organic,
      memberCount: 112,
      rating: 4.6,
      imageAsset: GardenImages.composting.assetPath,
      semanticLabel: GardenImages.composting.semanticLabel,
      fallbackIcon: GardenImages.composting.fallbackIcon,
      openingHours: 'Thu – Sun • 8:00 AM – 5:00 PM',
      establishedDate: DateTime(2024, 11, 8),
      highlights: const ['Free Mulch', 'Soil Testing', 'Hands-On Labs'],
      organizer: 'Hannah Ortiz',
    ),
  ];
}
