import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/app_theme.dart';
import 'package:greenora/core/constants/garden_images.dart';
import 'package:greenora/core/widgets/media/app_image.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('GardenImages catalog', () {
    test('covers all 7 required gardening themes', () {
      for (final category in GardenImageCategory.values) {
        expect(
          GardenImages.byCategory(category),
          isNotEmpty,
          reason: 'Missing curated photograph for $category',
        );
      }
    });

    test('every registered local image asset exists on disk', () {
      for (final photo in GardenImages.all) {
        expect(
          File(photo.assetPath).existsSync(),
          isTrue,
          reason: 'Asset file missing: ${photo.assetPath}',
        );
      }
    });
  });

  group('AppImage widget', () {
    testWidgets('shows branded fallback when asset path is missing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const AppImage(
            assetPath: 'assets/images/does_not_exist.jpg',
            width: 120,
            height: 80,
            fallbackIcon: Icons.spa_rounded,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.spa_rounded), findsOneWidget);
    });

    testWidgets('shows branded fallback when no source is supplied', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const AppImage(
            width: 120,
            height: 80,
            fallbackIcon: Icons.eco_rounded,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.eco_rounded), findsOneWidget);
    });

    testWidgets('uses CachedNetworkImage with loading indicator for URLs', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const AppImage(
            networkUrl: 'https://example.com/greenora-sample.jpg',
            width: 120,
            height: 80,
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CachedNetworkImage), findsOneWidget);
    });
  });
}
