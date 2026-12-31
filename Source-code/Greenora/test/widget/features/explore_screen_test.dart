import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> openExplore(
    WidgetTester tester, {
    Size size = const Size(960, 1200),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();
  }

  testWidgets('displays garden cards with details, search, and filters', (
    WidgetTester tester,
  ) async {
    await openExplore(tester);

    expect(find.text('Explore Gardens'), findsOneWidget);
    expect(find.text('Neighborhood Roots Collective'), findsOneWidget);
    expect(find.text('264 members'), findsOneWidget);
    expect(find.text('Old Mill Square • 0.5 km'), findsOneWidget);

    // Search filters live and shows empty state when unmatched.
    await tester.enterText(find.byType(TextField), 'Lavender');
    await tester.pumpAndSettle();
    expect(find.text('Cedar Herb & Lavender Beds'), findsOneWidget);
    expect(find.text('Neighborhood Roots Collective'), findsNothing);

    await tester.tap(find.byTooltip('Clear garden search'));
    await tester.pumpAndSettle();

    // Favorites-only filter shows seeded favorite.
    await tester.tap(find.widgetWithText(FilterChip, 'Favorites (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Sunlit Courtyard Terrace'), findsOneWidget);
    expect(find.text('1 garden'), findsOneWidget);
  });

  testWidgets('supports sorting and toggling favorites', (
    WidgetTester tester,
  ) async {
    await openExplore(tester);

    // Open sort menu and select Name (A–Z).
    await tester.tap(find.byTooltip('Sort gardens'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name (A–Z)').last);
    await tester.pumpAndSettle();
    expect(find.text('Name (A–Z)'), findsOneWidget);

    // Toggle favorite on Cedar Herb & Lavender Beds (first alphabetically).
    final favButton = find.byTooltip('Add Cedar Herb & Lavender Beds to favorites');
    await tester.ensureVisible(favButton);
    await tester.pumpAndSettle();
    await tester.tap(favButton);
    await tester.pumpAndSettle();

    // Verify favorite tooltip flipped and chip badge incremented to 2.
    expect(
      find.byTooltip('Remove Cedar Herb & Lavender Beds from favorites'),
      findsOneWidget,
    );
    await tester.drag(
      find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(find.text('Favorites (2)'), findsOneWidget);
  });

  testWidgets('navigates to garden details and updates membership', (
    WidgetTester tester,
  ) async {
    await openExplore(tester);

    await tester.tap(find.text('Sunlit Courtyard Terrace'));
    await tester.pumpAndSettle();

    expect(find.text('About this Garden'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);

    final joinButton = find.widgetWithText(FilledButton, 'Join Garden');
    await tester.ensureVisible(joinButton);
    await tester.tap(joinButton);
    await tester.pumpAndSettle();

    expect(find.text('Joined Garden'), findsOneWidget);
    expect(find.text('143'), findsOneWidget);

    // Pop back to Explore and confirm updated member count & Joined badge.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('143 members'), findsOneWidget);
    expect(find.text('Joined'), findsOneWidget);
  });
}
