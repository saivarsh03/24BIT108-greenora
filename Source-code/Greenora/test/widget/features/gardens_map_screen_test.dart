import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/services/location/location_service.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class _MockLocationService extends LocationService {
  _MockLocationService(this.result);

  final LocationLookupResult result;

  @override
  Future<LocationLookupResult> getCurrentLocation() async => result;
}

void main() {
  Future<void> openGardensMap(
    WidgetTester tester, {
    required LocationLookupResult locationResult,
  }) async {
    tester.view.physicalSize = const Size(960, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            _MockLocationService(locationResult),
          ),
        ],
        child: const GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open gardens map'));
    await tester.pumpAndSettle();
  }

  testWidgets('renders flutter_map, sample label, zoom controls, and markers', (
    WidgetTester tester,
  ) async {
    await openGardensMap(
      tester,
      locationResult: const LocationLookupResult(
        status: LocationStatus.granted,
        position: LatLng(45.515, -122.675),
      ),
    );

    expect(find.text('Gardens Map'), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Sample coordinates • 7 gardens'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.byTooltip('Zoom in'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsOneWidget);
    expect(find.byTooltip('My location'), findsOneWidget);

    // Zoom controls respond cleanly.
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pumpAndSettle();

    // Select a garden marker -> preview card opens -> navigate to details.
    await tester
        .tap(find.bySemanticsLabel('Select garden marker Sunlit Courtyard Terrace'));
    await tester.pumpAndSettle();

    expect(find.text('View Details'), findsOneWidget);
    expect(find.text('45.5152, -122.6784 • Sample'), findsOneWidget);

    await tester.tap(find.text('View Details'));
    await tester.pumpAndSettle();
    expect(find.text('About this Garden'), findsOneWidget);
  });

  testWidgets('handles granted current location cleanly', (
    WidgetTester tester,
  ) async {
    await openGardensMap(
      tester,
      locationResult: const LocationLookupResult(
        status: LocationStatus.granted,
        position: LatLng(45.518, -122.672),
      ),
    );

    await tester.tap(find.byTooltip('My location'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Your current location'), findsOneWidget);
    expect(find.text('Centered on your current location.'), findsOneWidget);
  });

  testWidgets('handles denied location permission gracefully', (
    WidgetTester tester,
  ) async {
    await openGardensMap(
      tester,
      locationResult: const LocationLookupResult(
        status: LocationStatus.denied,
        message:
            'Location permission denied. You can still browse sample gardens.',
      ),
    );

    await tester.tap(find.byTooltip('My location'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Location permission denied. You can still browse sample gardens.',
      ),
      findsOneWidget,
    );
  });
}
