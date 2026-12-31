import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';
import 'package:greenora/services/local/photo_picker_service.dart';
import 'package:material_ui/material_ui.dart';

// Minimal valid 1x1 PNG pixel bytes for preview tests.
final _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _FakePhotoPickerService extends PhotoPickerService {
  _FakePhotoPickerService(this.photo);

  final PickedPhoto? photo;

  @override
  Future<PickedPhoto?> pickFromGallery() async => photo;

  @override
  Future<PickedPhoto?> pickFromCamera() async => photo;
}

void main() {
  Future<void> openCommunity(
    WidgetTester tester, {
    PickedPhoto? mockPhoto,
  }) async {
    tester.view.physicalSize = const Size(960, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          photoPickerServiceProvider.overrideWithValue(
            _FakePhotoPickerService(mockPhoto),
          ),
        ],
        child: const GreenoraApp(),
      ),
    );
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

    expect(find.text('48 Likes'), findsOneWidget);
    await tester.tap(find.text('48 Likes'));
    await tester.pumpAndSettle();
    expect(find.text('49 Likes'), findsOneWidget);
    await tester.tap(find.text('49 Likes'));
    await tester.pumpAndSettle();
    expect(find.text('48 Likes'), findsOneWidget);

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

    // Delete locally authored comment and confirm count decrements immediately.
    await tester.tap(find.byTooltip('Delete comment'));
    await tester.pumpAndSettle();
    expect(find.text('Comments (1)'), findsOneWidget);
    expect(find.text('Count me in for Saturday morning!'), findsNothing);
  });

  testWidgets('validates create post form, previews device photo, and publishes',
      (WidgetTester tester) async {
    await openCommunity(
      tester,
      mockPhoto: PickedPhoto(
        name: 'mint_cuttings.png',
        bytes: _samplePngBytes,
      ),
    );

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(find.text('Create Post'), findsOneWidget);

    // Validation errors shown on empty submit.
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a title for your post.'), findsOneWidget);
    expect(find.text('Please add a short description.'), findsOneWidget);

    // Pick a photo and verify preview appears.
    await tester.tap(find.text('Choose from Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('mint_cuttings.png'), findsOneWidget);
    expect(find.byTooltip('Remove photo'), findsOneWidget);

    // Fill valid fields and publish.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Post Title'),
      'Mint Cuttings Ready',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Rooted six spearmint stems in warm window light.',
    );
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Mint Cuttings Ready'), findsOneWidget);
    expect(find.text('Post published to Community!'), findsOneWidget);
  });

  testWidgets('cancel confirms discard when form has unsaved text', (
    WidgetTester tester,
  ) async {
    await openCommunity(tester);

    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Post Title'),
      'Draft Post',
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Discard post?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.text('Community'), findsWidgets);
    expect(find.text('Draft Post'), findsNothing);
  });
}
