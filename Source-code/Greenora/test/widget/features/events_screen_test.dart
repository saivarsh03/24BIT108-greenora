import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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

  testWidgets('separates upcoming and completed events cleanly', (
    WidgetTester tester,
  ) async {
    await openEvents(tester);

    expect(find.text('Activities & Events'), findsOneWidget);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Completed (3)'), findsOneWidget);

    // Upcoming events visible on first tab.
    expect(find.text('Terracotta Repotting Workshop'), findsOneWidget);
    expect(find.text('Jan 04, 2027 • 10:00 AM – 12:00 PM'), findsOneWidget);
    expect(find.text('Autumn Heirloom Harvest Share'), findsNothing);

    // Toggle RSVP updates spots count.
    expect(find.text('6 spots left'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'RSVP').first);
    await tester.pumpAndSettle();
    expect(find.text('5 spots left'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Going'), findsOneWidget);

    // Switch to Completed tab.
    await tester.tap(find.text('Completed (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Autumn Heirloom Harvest Share'), findsOneWidget);
    expect(find.text('38 growers attended'), findsOneWidget);
    expect(find.text('Terracotta Repotting Workshop'), findsNothing);
  });

  testWidgets('filters both tabs by event category', (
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
