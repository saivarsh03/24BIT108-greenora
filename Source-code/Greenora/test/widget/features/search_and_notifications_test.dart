import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('unified search queries gardens, learning topics, and posts', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Unified search'));
    await tester.pumpAndSettle();

    expect(find.text('Search Greenora'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Compost'));
    await tester.pumpAndSettle();

    expect(find.text('EarthCycle Compost Garden'), findsOneWidget);
    expect(
      find.text('Apartment & Backyard Composting Basics'),
      findsOneWidget,
    );
    expect(
      find.text('Weekend Winter Mulch & Compost Drop-Off'),
      findsOneWidget,
    );

    // Filter to Learning only.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Learning (1)'));
    await tester.pumpAndSettle();
    expect(find.text('EarthCycle Compost Garden'), findsNothing);
    expect(
      find.text('Apartment & Backyard Composting Basics'),
      findsOneWidget,
    );
  });

  testWidgets('notification center manages read/unread and mark all read', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Unread (6)'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark as read').first);
    await tester.pumpAndSettle();
    expect(find.text('Unread (5)'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Unread (0)'), findsOneWidget);
  });
}
