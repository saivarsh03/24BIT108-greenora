import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/app/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> checkViewport(
    WidgetTester tester,
    Size size,
    ThemeMode mode,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(themeModeProvider.notifier).setThemeMode(mode);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Home @ $size $mode');

    final navBar = find.byType(NavigationBar);

    for (final tab in ['Explore', 'Community', 'Learn', 'Profile']) {
      await tester.tap(find.descendant(of: navBar, matching: find.text(tab)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$tab @ $size $mode');
    }

    // Open sub-routes: My Progress, Tasks, Search, Notifications, Events.
    await tester.tap(find.text('My Progress'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'MyProgress @ $size $mode');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gardening Tasks'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Tasks @ $size $mode');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Unified search'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Search @ $size $mode');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'Notifications @ $size $mode',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Activities & Events'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'Events @ $size $mode');
  }

  testWidgets('all core screens render cleanly at 360x640 light mode', (
    WidgetTester tester,
  ) async {
    await checkViewport(tester, const Size(360, 640), ThemeMode.light);
  });

  testWidgets('all core screens render cleanly at 390x844 dark mode', (
    WidgetTester tester,
  ) async {
    await checkViewport(tester, const Size(390, 844), ThemeMode.dark);
  });

  testWidgets('all core screens render cleanly at 1024x900 tablet light mode', (
    WidgetTester tester,
  ) async {
    await checkViewport(tester, const Size(1024, 900), ThemeMode.light);
  });
}
