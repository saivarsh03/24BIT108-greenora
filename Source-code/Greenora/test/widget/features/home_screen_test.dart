import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder finder, {
    double step = -320,
    int maxScrolls = 15,
  }) async {
    final verticalList = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    for (var i = 0; i < maxScrolls && finder.evaluate().isEmpty; i++) {
      await tester.drag(verticalList, Offset(0, step));
      await tester.pumpAndSettle();
    }
    expect(finder, findsWidgets);
  }

  testWidgets('renders all dashboard sections without overflow on phone', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester, size: const Size(390, 844));

    expect(find.text('Welcome back, Grower'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);

    await scrollTo(tester, find.text('Plants Tracked'));
    expect(find.text('Active Gardens'), findsOneWidget);

    await scrollTo(tester, find.text('Sunlit Courtyard Terrace'));
    expect(find.text('Sunlit Courtyard Terrace'), findsOneWidget);

    await scrollTo(tester, find.text('Terracotta Repotting Workshop'));
    expect(find.text('Terracotta Repotting Workshop'), findsOneWidget);

    await scrollTo(tester, find.text('Cooler nights ahead this weekend'));
    expect(find.text('Cooler nights ahead this weekend'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders responsively on tablet width without overflow', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester, size: const Size(960, 1200));

    expect(find.text('Welcome back, Grower'), findsOneWidget);
    expect(find.text('Plants Tracked'), findsOneWidget);
    expect(find.text('Featured Gardens'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters gardens, events, and announcements and clears', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester, size: const Size(960, 1200));

    await tester.enterText(find.byType(TextField), 'Compost');
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('No featured gardens match your search.'));
    await scrollTo(tester, find.text('Apartment Composting Lab'));
    await scrollTo(tester, find.text('Fresh organic compost drop-off open'));

    await scrollTo(tester, find.byTooltip('Clear search'), step: 320);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Sunlit Courtyard Terrace'));
    expect(find.text('Sunlit Courtyard Terrace'), findsOneWidget);
  });

  testWidgets('supports RSVP toggle and announcement dismissal', (
    WidgetTester tester,
  ) async {
    await pumpHome(tester, size: const Size(960, 1200));

    final rsvpButtons = find.widgetWithText(FilledButton, 'RSVP');
    await scrollTo(tester, rsvpButtons);
    await tester.ensureVisible(rsvpButtons.first);
    await tester.tap(rsvpButtons.first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Going'), findsOneWidget);

    final dismissButton =
        find.byTooltip('Dismiss Cooler nights ahead this weekend');
    await scrollTo(tester, dismissButton);
    await tester.ensureVisible(dismissButton);
    await tester.tap(dismissButton);
    await tester.pumpAndSettle();
    expect(find.text('Cooler nights ahead this weekend'), findsNothing);
  });
}
