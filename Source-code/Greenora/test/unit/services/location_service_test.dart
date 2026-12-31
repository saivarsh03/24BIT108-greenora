import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/features/maps/providers/gardens_map_provider.dart';
import 'package:greenora/models/garden.dart';
import 'package:greenora/services/location/location_service.dart';
import 'package:latlong2/latlong.dart';

class _FakeLocationService extends LocationService {
  _FakeLocationService(this.result);

  final LocationLookupResult result;

  @override
  Future<LocationLookupResult> getCurrentLocation() async => result;
}

void main() {
  test('locationServiceProvider override returns expected lookup result',
      () async {
    final container = ProviderContainer(
      overrides: [
        locationServiceProvider.overrideWithValue(
          _FakeLocationService(
            const LocationLookupResult(
              status: LocationStatus.granted,
              position: LatLng(45.52, -122.67),
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result =
        await container.read(locationServiceProvider).getCurrentLocation();
    expect(result.isSuccess, isTrue);
    expect(result.position?.latitude, closeTo(45.52, 0.001));
  });

  test('gardensMapProvider filters markers and tracks selection', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final all = container.read(mapFilteredGardensProvider);
    expect(all.length, 7);

    container.read(gardensMapProvider.notifier).selectGarden('garden_sunlit');
    expect(container.read(gardensMapProvider).selectedGardenId, 'garden_sunlit');

    container
        .read(gardensMapProvider.notifier)
        .selectCategory(GardenCategory.herbs);
    final herbs = container.read(mapFilteredGardensProvider);
    expect(herbs.length, 1);
    expect(herbs.first.id, 'garden_cedar_herbs');
    expect(container.read(gardensMapProvider).selectedGardenId, isNull);
  });
}
