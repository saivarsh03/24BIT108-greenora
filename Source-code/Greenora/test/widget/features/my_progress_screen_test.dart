import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openMyProgress(WidgetTester tester) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Progress'));
    await tester.pumpAndSettle();
  }

  testWidgets('displays progress ring, stats, charts, tasks, and achievements',
      (WidgetTester tester) async {
    await openMyProgress(tester);

    expect(find.text('My Progress'), findsOneWidget);
    expect(find.text('Growing Momentum'), findsOneWidget);
    expect(find.text('Weekly Activity'), findsOneWidget);
    expect(find.text('Joined Gardens'), findsWidgets);
    expect(find.text('Completed Lessons'), findsOneWidget);
    expect(find.text('Registered Events'), findsWidgets);

    // Toggle a gardening task and verify live count updates.
    expect(find.text('1/4'), findsOneWidget);
    final taskTile = find.text('Aerate Compost Bin');
    await tester.ensureVisible(taskTile);
    await tester.tap(taskTile);
    await tester.pumpAndSettle();
    expect(find.text('2/4'), findsOneWidget);

    // Scroll to achievements and confirm First Sprout is unlocked.
    final verticalList = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    for (var i = 0; i < 6 && find.text('Achievements').evaluate().isEmpty; i++) {
      await tester.drag(verticalList.last, const Offset(0, -320));
      await tester.pumpAndSettle();
    }
    expect(find.text('First Sprout'), findsOneWidget);
    expect(find.text('Eco Champion'), findsOneWidget);
  });
}
