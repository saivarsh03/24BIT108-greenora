import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('bottom navigation renders all 5 tabs and switches screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    // All 5 tab labels exist in the bottom NavigationBar.
    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    for (final label in ['Home', 'Explore', 'Community', 'Learn', 'Profile']) {
      expect(
        find.descendant(of: navBar, matching: find.text(label)),
        findsOneWidget,
      );
    }

    // Starts on Home with selected filled home icon.
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.home_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.explore_outlined),
      ),
      findsOneWidget,
    );

    // Switch through each tab and confirm screen & selected icon update.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();
    expect(find.text('Monstera Deliciosa'), findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.explore_rounded)),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Community')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Maya Lin'), findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.groups_rounded)),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: navBar, matching: find.text('Learn')));
    await tester.pumpAndSettle();
    expect(find.text('Reading Soil Moisture'), findsOneWidget);
    expect(
      find.descendant(
        of: navBar,
        matching: find.byIcon(Icons.menu_book_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(find.text('Greenora Grower'), findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.byIcon(Icons.person_rounded)),
      findsOneWidget,
    );
  });

  testWidgets('preserves navigation and widget state across tab switches', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);

    // Complete a task on Home.
    expect(find.text('0 of 3 tasks completed'), findsOneWidget);
    await tester.tap(find.text('Water Monstera Deliciosa'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 tasks completed'), findsOneWidget);

    // Select a category filter on Explore.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Succulents'));
    await tester.pumpAndSettle();
    expect(find.text('Terracotta Jade Plant'), findsOneWidget);
    expect(find.text('Monstera Deliciosa'), findsNothing);

    // Visit Profile and switch back to Home and Explore.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 tasks completed'), findsOneWidget);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Explore')));
    await tester.pumpAndSettle();
    expect(find.text('Terracotta Jade Plant'), findsOneWidget);
    expect(find.text('Monstera Deliciosa'), findsNothing);
  });
}
