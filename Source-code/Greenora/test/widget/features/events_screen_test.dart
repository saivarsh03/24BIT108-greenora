import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openEvents(WidgetTester tester) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Activities & Events'));
    await tester.pumpAndSettle();
  }

  testWidgets('registers and cancels events with confirmation dialogs', (
    WidgetTester tester,
  ) async {
    await openEvents(tester);

    expect(find.text('Activities & Events'), findsOneWidget);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Registered (0)'), findsOneWidget);
    expect(find.text('Completed (3)'), findsOneWidget);

    // Open registration confirmation dialog.
    expect(find.text('6 spots left'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Register').first);
    await tester.pumpAndSettle();
    expect(find.text('Confirm registration'), findsOneWidget);

    // Confirm registration.
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('5 spots left'), findsOneWidget);
    expect(find.text('Registered (1)'), findsOneWidget);

    // Switch to Registered tab and verify event is displayed there.
    await tester.tap(find.text('Registered (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Terracotta Repotting Workshop'), findsOneWidget);

    // Cancel registration via confirmation dialog.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Registered'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel registration?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel Spot'));
    await tester.pumpAndSettle();

    expect(find.text('Registered (0)'), findsOneWidget);
    expect(
      find.text('You have not registered for any upcoming events yet.'),
      findsOneWidget,
    );

    // Switch to Completed tab.
    await tester.tap(find.text('Completed (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Autumn Heirloom Harvest Share'), findsOneWidget);
    expect(find.text('38 growers attended'), findsOneWidget);
  });

  testWidgets('filters all tabs by event category', (
    WidgetTester tester,
  ) async {
    await openEvents(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Workshop'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.text('Terracotta Repotting Workshop'), findsOneWidget);

    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Culinary Herb Drying Circle'), findsOneWidget);
  });
}
