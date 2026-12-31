import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/models/learning_topic.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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

  testWidgets('displays all 6 categories, search, and saved filter', (
    WidgetTester tester,
  ) async {
    await openLearn(tester);

    expect(find.text('Learning Hub'), findsOneWidget);
    expect(find.text('0 of 6 guides completed'), findsOneWidget);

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

  testWidgets('opens topic details and updates completion progress', (
    WidgetTester tester,
  ) async {
    await openLearn(tester);

    await tester.tap(find.text('Reading Soil Moisture'));
    await tester.pumpAndSettle();

    expect(find.text('Step-by-Step Guide'), findsOneWidget);
    expect(find.text('Quick Tips'), findsOneWidget);

    final completeButton =
        find.widgetWithText(FilledButton, 'Mark as Completed');
    final verticalList = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    for (var i = 0; i < 8 && completeButton.evaluate().isEmpty; i++) {
      await tester.drag(verticalList.last, const Offset(0, -320));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(completeButton);
    await tester.pumpAndSettle();
    await tester.tap(completeButton);
    await tester.pumpAndSettle();
    expect(find.text('Completed • Tap to Undo'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 guides completed'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });
}
