import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/models/learning_topic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openLearn(WidgetTester tester) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Learn')));
    await tester.pumpAndSettle();
  }

  testWidgets('displays all 6 categories, search, and progress summary', (
    WidgetTester tester,
  ) async {
    await openLearn(tester);

    expect(find.text('Learning Hub'), findsOneWidget);
    expect(
      find.text('0 of 6 guides completed • 0/18 steps'),
      findsOneWidget,
    );
    expect(find.text('0%'), findsOneWidget);

    for (final category in LearningCategory.values) {
      expect(find.widgetWithText(ChoiceChip, category.label), findsOneWidget);
    }

    await tester.tap(find.widgetWithText(ChoiceChip, 'Composting'));
    await tester.pumpAndSettle();
    expect(
      find.text('Apartment & Backyard Composting Basics'),
      findsOneWidget,
    );
    expect(find.text('Reading Soil Moisture'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Pollinator');
    await tester.pumpAndSettle();
    expect(
      find.text('Designing Pollinator & Zero-Waste Gardens'),
      findsOneWidget,
    );
  });

  testWidgets('tracks step-by-step lesson progress and updates percentages', (
    WidgetTester tester,
  ) async {
    await openLearn(tester);

    await tester.tap(find.text('Reading Soil Moisture'));
    await tester.pumpAndSettle();

    expect(find.text('0 of 3 steps completed'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    // Complete step 1 -> 33%.
    await tester.tap(find.text('Check the top two inches'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 steps completed'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);

    // Complete step 2 -> 67%.
    await tester.tap(find.text('Water deeply at sunrise'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 3 steps completed'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);

    // Complete final step -> 100% and auto-completes topic.
    await tester.tap(find.text('Mulch to lock in moisture'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 steps completed'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      find.text('1 of 6 guides completed • 3/18 steps'),
      findsOneWidget,
    );
    expect(find.text('17%'), findsOneWidget);
    expect(find.text('3/3 steps • 100%'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });
}
