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

  testWidgets('Profile dark theme switch updates ThemeMode reactively', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();

    final darkSwitch = find.byType(Switch);
    await tester.ensureVisible(darkSwitch);
    await tester.tap(darkSwitch);
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(find.text('Enabled'), findsOneWidget);
  });

  testWidgets('Home AppBar icon actions expose accessible tooltips', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: GreenoraApp()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Unified search'), findsOneWidget);
    expect(find.byTooltip('Activities & Events'), findsOneWidget);
    expect(find.byTooltip('Notifications'), findsOneWidget);
  });
}
