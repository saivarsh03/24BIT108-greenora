import 'package:greenora/app/theme/app_colors.dart';
import 'package:greenora/app/theme/app_theme_tokens.dart';
import 'package:greenora/app/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 light and dark themes for Greenora.
///
/// Built around the brand palette:
/// Terracotta (`#C8795B`), Dusty Peach (`#E8C9B5`), Warm Cream (`#F7F0E6`),
/// Muted Plum (`#766477`), Dark Cocoa (`#493B36`), and White (`#FFFFFF`).
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
        colorScheme: lightColorScheme,
        semanticColors: AppSemanticColors.light,
        scaffoldBackground: AppColors.lightBackground,
        cardColor: AppColors.lightSurfaceLowest,
        inputFillColor: AppColors.lightSurfaceLow,
        borderColor: AppColors.lightBorder,
        textPrimary: AppColors.lightTextPrimary,
        textSecondary: AppColors.lightTextSecondary,
      );

  static ThemeData get dark => _buildTheme(
        colorScheme: darkColorScheme,
        semanticColors: AppSemanticColors.dark,
        scaffoldBackground: AppColors.darkBackground,
        cardColor: AppColors.darkSurfaceContainer,
        inputFillColor: AppColors.darkSurfaceLow,
        borderColor: AppColors.darkBorder,
        textPrimary: AppColors.darkTextPrimary,
        textSecondary: AppColors.darkTextSecondary,
      );

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.terracotta,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.dustyPeach,
    onPrimaryContainer: AppColors.darkCocoa,
    secondary: AppColors.mutedPlum,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.mutedPlumSoft,
    onSecondaryContainer: AppColors.mutedPlumDeep,
    tertiary: AppColors.darkCocoa,
    onTertiary: AppColors.white,
    tertiaryContainer: AppColors.dustyPeachSoft,
    onTertiaryContainer: AppColors.darkCocoa,
    error: AppColors.errorLight,
    onError: AppColors.white,
    errorContainer: Color(0xFFF9DFDC),
    onErrorContainer: Color(0xFF4A1812),
    surface: AppColors.lightSurface,
    onSurface: AppColors.darkCocoa,
    onSurfaceVariant: AppColors.lightTextSecondary,
    surfaceContainerLowest: AppColors.lightSurfaceLowest,
    surfaceContainerLow: AppColors.lightSurfaceLow,
    surfaceContainer: AppColors.lightSurfaceContainer,
    surfaceContainerHigh: AppColors.lightSurfaceHigh,
    surfaceContainerHighest: AppColors.lightSurfaceHighest,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightBorder,
    shadow: AppColors.darkCocoa,
    scrim: Color(0xFF1F1816),
    inverseSurface: AppColors.darkCocoa,
    onInverseSurface: AppColors.warmCream,
    inversePrimary: AppColors.dustyPeach,
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.terracottaLight,
    onPrimary: Color(0xFF2A1D18),
    primaryContainer: AppColors.terracottaDarkContainer,
    onPrimaryContainer: AppColors.dustyPeach,
    secondary: AppColors.mutedPlumLight,
    onSecondary: Color(0xFF271F28),
    secondaryContainer: AppColors.mutedPlumDarkContainer,
    onSecondaryContainer: Color(0xFFEEE6EF),
    tertiary: AppColors.dustyPeach,
    onTertiary: AppColors.darkCocoa,
    tertiaryContainer: AppColors.darkCocoa,
    onTertiaryContainer: AppColors.warmCream,
    error: AppColors.errorDark,
    onError: Color(0xFF3E130E),
    errorContainer: Color(0xFF62261F),
    onErrorContainer: Color(0xFFFADAD6),
    surface: AppColors.darkSurface,
    onSurface: AppColors.warmCream,
    onSurfaceVariant: AppColors.dustyPeach,
    surfaceContainerLowest: AppColors.darkSurfaceLowest,
    surfaceContainerLow: AppColors.darkSurfaceLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceHigh,
    surfaceContainerHighest: AppColors.darkSurfaceHighest,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkBorder,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.warmCream,
    onInverseSurface: AppColors.darkCocoa,
    inversePrimary: AppColors.terracotta,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppSemanticColors semanticColors,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color inputFillColor,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final textTheme = AppTypography.buildTextTheme(
      primaryColor: textPrimary,
      secondaryColor: textSecondary,
    );
    final isDark = colorScheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      extensions: [semanticColors],

      // Consistent icon styling
      iconTheme: IconThemeData(
        size: AppIconSize.md,
        color: colorScheme.onSurface,
      ),
      primaryIconTheme: IconThemeData(
        size: AppIconSize.md,
        color: colorScheme.primary,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          iconSize: AppIconSize.md,
          minimumSize: const Size(48, 48),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
      ),

      // Top app bar
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.none,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(
          size: AppIconSize.md,
          color: textPrimary,
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.card,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(
            color: borderColor,
            width: AppElevation.borderWidth,
          ),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: AppElevation.none,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
          textStyle: textTheme.labelLarge,
          side: BorderSide(
            color: colorScheme.outline,
            width: AppElevation.borderWidth,
          ),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: semanticColors.terracottaAccent,
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: AppElevation.floating,
        iconSize: AppIconSize.md,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium,
        labelStyle: textTheme.bodyMedium,
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: borderColor,
            width: AppElevation.borderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: borderColor,
            width: AppElevation.borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: AppElevation.focusBorderWidth,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppElevation.borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppElevation.focusBorderWidth,
          ),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: colorScheme.primaryContainer,
        disabledColor: colorScheme.surfaceContainer,
        side: BorderSide(
          color: borderColor,
          width: AppElevation.borderWidth,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: textPrimary),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
        iconTheme: IconThemeData(
          size: AppIconSize.xs,
          color: colorScheme.secondary,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillAll),
      ),

      // Bottom navigation bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurfaceLow : AppColors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        elevation: AppElevation.none,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: AppIconSize.md,
            color: isSelected
                ? colorScheme.onPrimaryContainer
                : textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? textPrimary : textSecondary,
          );
        }),
      ),

      // Tabs
      tabBarTheme: TabBarThemeData(
        labelColor: textPrimary,
        unselectedLabelColor: textSecondary,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelMedium,
        indicatorColor: colorScheme.primary,
        dividerColor: borderColor,
      ),

      // List tiles
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.secondary,
        textColor: textPrimary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),

      // Dividers
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: AppElevation.borderWidth,
        space: AppSpacing.lg,
      ),

      // Bottom sheets & dialogs
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colorScheme.outline,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.dialog,
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      ),

      // Snackbars
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.warmCream : AppColors.darkCocoa,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? AppColors.darkCocoa : AppColors.warmCream,
        ),
        actionTextColor:
            isDark ? AppColors.terracottaDeep : AppColors.dustyPeach,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),

      // Switches & progress indicators
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainer;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.primaryContainer,
        circularTrackColor: colorScheme.primaryContainer,
      ),
    );
  }
}
