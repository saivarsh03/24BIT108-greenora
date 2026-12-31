import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/explore/providers/explore_provider.dart';
import 'package:greenora/models/garden.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Garden lookup and filtering', () {
    test('findGardenById returns matching garden and null for unknown ID', () {
      final found = findGardenById('garden_sunlit');
      expect(found, isNotNull);
      expect(found?.name, 'Sunlit Courtyard Terrace');
      expect(findGardenById('non_existent_garden'), isNull);
    });

    test('filters by category, search query, and favorites-only toggle', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(exploreProvider.notifier);

      notifier.selectCategory(GardenCategory.vegetables);
      final vegGardens = container.read(filteredGardensProvider);
      expect(vegGardens.length, 1);
      expect(vegGardens.first.id, 'garden_harvest_plot');

      notifier.selectCategory(null);
      notifier.setSearchQuery('Portland');
      expect(
        container.read(filteredGardensProvider).length,
        ExploreSeedData.gardens.length,
      );

      notifier.clearSearch();
      notifier.toggleFavoritesOnly();
      final favorites = container.read(filteredGardensProvider);
      expect(favorites.length, 1);
      expect(favorites.first.id, 'garden_sunlit');
    });

    test('sorts gardens by rating, newest, name, and member count', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(exploreProvider.notifier);

      notifier.setSortOption(GardenSortOption.nameAZ);
      final byName = container.read(filteredGardensProvider);
      expect(byName.first.name, 'Cedar Herb & Lavender Beds');

      notifier.setSortOption(GardenSortOption.topRated);
      final byRating = container.read(filteredGardensProvider);
      expect(byRating.first.rating, 5.0);

      notifier.setSortOption(GardenSortOption.newest);
      final byNewest = container.read(filteredGardensProvider);
      expect(byNewest.first.id, 'garden_neighbors_hub');

      notifier.setSortOption(GardenSortOption.mostMembers);
      final byMembers = container.read(filteredGardensProvider);
      expect(byMembers.first.memberCount, 264);
    });
  });
}
