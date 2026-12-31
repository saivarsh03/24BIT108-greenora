import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> openCommunity(WidgetTester tester) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester
        .tap(find.descendant(of: navBar, matching: find.text('Community')));
    await tester.pumpAndSettle();
  }

  testWidgets('displays announcements, posts, likes, and filters', (
    WidgetTester tester,
  ) async {
    await openCommunity(tester);

    expect(find.text('Weekend Winter Mulch & Compost Drop-Off'), findsOneWidget);
    expect(find.text('Greenora Team'), findsOneWidget);
    expect(find.text('Maya Lin'), findsOneWidget);

    // Toggle like on announcement and verify count increments.
    expect(find.text('48 Likes'), findsOneWidget);
    await tester.tap(find.text('48 Likes'));
    await tester.pumpAndSettle();
    expect(find.text('49 Likes'), findsOneWidget);

    // Filter to Harvest posts only.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Harvest'));
    await tester.pumpAndSettle();
    expect(find.text('Sofia Gomez'), findsOneWidget);
    expect(find.text('Maya Lin'), findsNothing);
  });

  testWidgets('opens comments bottom sheet and adds a new comment', (
    WidgetTester tester,
  ) async {
    await openCommunity(tester);

    await tester.tap(find.text('1 Comment').first);
    await tester.pumpAndSettle();

    expect(find.text('Comments (1)'), findsOneWidget);
    expect(
      find.text('Thank you! Bringing two totes for the courtyard rosemary beds.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Write a comment...'),
      'Count me in for Saturday morning!',
    );
    await tester.tap(find.byTooltip('Post comment'));
    await tester.pumpAndSettle();

    expect(find.text('Comments (2)'), findsOneWidget);
    expect(find.text('Count me in for Saturday morning!'), findsOneWidget);
  });

  testWidgets('creates a new post from the Share composer', (
    WidgetTester tester,
  ) async {
    await openCommunity(tester);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Mint Cuttings Ready',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Update or Tip'),
      'Rooted six spearmint stems in warm window light.',
    );
    await tester.tap(find.text('Publish Post'));
    await tester.pumpAndSettle();

    expect(find.text('Mint Cuttings Ready'), findsOneWidget);
  });
}
