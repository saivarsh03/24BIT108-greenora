import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/app/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppColors palette tokens', () {
    test('match requested brand hex values exactly', () {
      expect(AppColors.terracotta, const Color(0xFFC8795B));
      expect(AppColors.dustyPeach, const Color(0xFFE8C9B5));
      expect(AppColors.warmCream, const Color(0xFFF7F0E6));
      expect(AppColors.mutedPlum, const Color(0xFF766477));
      expect(AppColors.darkCocoa, const Color(0xFF493B36));
      expect(AppColors.white, const Color(0xFFFFFFFF));
    });
  });

  group('AppTheme light & dark', () {
    test('light theme configures Material 3 scheme, cards, and icons', () {
      final theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.terracotta);
      expect(theme.colorScheme.primaryContainer, AppColors.dustyPeach);
      expect(theme.colorScheme.secondary, AppColors.mutedPlum);
      expect(theme.colorScheme.onSurface, AppColors.darkCocoa);
      expect(theme.scaffoldBackgroundColor, AppColors.warmCream);
      expect(theme.cardTheme.color, AppColors.white);
      expect(theme.iconTheme.size, AppIconSize.md);
      expect(
        theme.extension<AppSemanticColors>(),
        equals(AppSemanticColors.light),
      );
    });

    test('dark theme configures Material 3 scheme, cards, and icons', () {
      final theme = AppTheme.dark;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.onSurface, AppColors.warmCream);
      expect(theme.colorScheme.onSurfaceVariant, AppColors.dustyPeach);
      expect(theme.cardTheme.color, AppColors.darkSurfaceContainer);
      expect(theme.iconTheme.size, AppIconSize.md);
      expect(
        theme.extension<AppSemanticColors>(),
        equals(AppSemanticColors.dark),
      );
    });

    test('card shape uses consistent rounded corners', () {
      final lightShape = AppTheme.light.cardTheme.shape as RoundedRectangleBorder;
      final darkShape = AppTheme.dark.cardTheme.shape as RoundedRectangleBorder;

      expect(lightShape.borderRadius, AppRadius.lgAll);
      expect(darkShape.borderRadius, AppRadius.lgAll);
    });
  });

  group('themeModeProvider', () {
    test('defaults to system and updates cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);

      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);

      container.read(themeModeProvider.notifier).toggleLightDark();
      expect(container.read(themeModeProvider), ThemeMode.light);
    });
  });
}
