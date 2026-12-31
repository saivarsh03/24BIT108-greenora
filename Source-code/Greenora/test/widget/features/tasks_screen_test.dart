import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openTasks(WidgetTester tester) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gardening Tasks'));
    await tester.pumpAndSettle();
  }

  testWidgets('creates, edits, completes, and deletes tasks cleanly', (
    WidgetTester tester,
  ) async {
    await openTasks(tester);

    expect(find.text('Pending (3)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    // Create task
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Task Title'),
      'Feed Tomato Bed',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Top-dress with screened compost.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Task'));
    await tester.pumpAndSettle();

    expect(find.text('Pending (4)'), findsOneWidget);
    expect(find.text('Feed Tomato Bed'), findsOneWidget);

    // Edit task (dismiss toast before opening bottom sheet)
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit Feed Tomato Bed'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Task Title'),
      'Mulch Tomato Bed',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Mulch Tomato Bed'), findsOneWidget);

    // Complete task -> moves to Completed tab
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Complete Mulch Tomato Bed'));
    await tester.pumpAndSettle();
    expect(find.text('Pending (3)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);

    await tester.tap(find.text('Completed (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Mulch Tomato Bed'), findsOneWidget);

    // Delete with confirmation
    await tester.tap(find.byTooltip('Delete Mulch Tomato Bed'));
    await tester.pumpAndSettle();
    expect(find.text('Delete task?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.text('Mulch Tomato Bed'), findsNothing);
  });
}
