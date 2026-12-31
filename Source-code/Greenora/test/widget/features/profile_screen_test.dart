import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/services/local/photo_picker_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _sampleBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _FakePhotoPicker extends PhotoPickerService {
  @override
  Future<PickedPhoto?> pickFromCamera() async =>
      PickedPhoto(name: 'avatar.png', bytes: _sampleBytes);

  @override
  Future<PickedPhoto?> pickFromGallery() async =>
      PickedPhoto(name: 'avatar.png', bytes: _sampleBytes);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders profile sections and supports editing with photo', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoPickerServiceProvider.overrideWithValue(_FakePhotoPicker()),
        ],
        child: const GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();

    expect(find.text('Greenora Grower'), findsOneWidget);
    expect(find.text('Joined Gardens'), findsOneWidget);
    expect(find.text('Saved Gardens'), findsOneWidget);
    expect(find.text('Sunlit Courtyard Terrace'), findsOneWidget);
    expect(find.text('Learning History'), findsOneWidget);
    expect(find.text('Activity History'), findsOneWidget);

    // Edit profile details + select profile photo from gallery.
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Remove'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Display Name'),
      'Maya Woods',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Eugene, OR',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Maya Woods'), findsOneWidget);
    expect(find.text('Eugene, OR'), findsOneWidget);
    expect(find.text('Profile updated.'), findsOneWidget);
  });
}
