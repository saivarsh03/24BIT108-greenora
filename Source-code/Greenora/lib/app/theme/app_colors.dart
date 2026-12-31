import 'package:material_ui/material_ui.dart';

/// Core brand palette and tonal neutrals for Greenora.
///
/// Requested core brand colors:
/// - Terracotta:  `#C8795B`
/// - Dusty Peach: `#E8C9B5`
/// - Warm Cream:  `#F7F0E6`
/// - Muted Plum:  `#766477`
/// - Dark Cocoa:  `#493B36`
/// - White:       `#FFFFFF`
abstract final class AppColors {
  // Core brand colors
  static const Color terracotta = Color(0xFFC8795B);
  static const Color dustyPeach = Color(0xFFE8C9B5);
  static const Color warmCream = Color(0xFFF7F0E6);
  static const Color mutedPlum = Color(0xFF766477);
  static const Color darkCocoa = Color(0xFF493B36);
  static const Color white = Color(0xFFFFFFFF);

  // Derived tonal accents
  static const Color terracottaDeep = Color(0xFF9E563B);
  static const Color terracottaLight = Color(0xFFDF9B80);
  static const Color terracottaDarkContainer = Color(0xFF5D3729);
  static const Color dustyPeachSoft = Color(0xFFF2E2D6);
  static const Color mutedPlumSoft = Color(0xFFEBE4EC);
  static const Color mutedPlumDeep = Color(0xFF3F3340);
  static const Color mutedPlumLight = Color(0xFFB9A7BA);
  static const Color mutedPlumDarkContainer = Color(0xFF4C3E4D);

  // Light theme surfaces & borders
  static const Color lightBackground = warmCream;
  static const Color lightSurface = warmCream;
  static const Color lightSurfaceLowest = white;
  static const Color lightSurfaceLow = Color(0xFFFCF8F2);
  static const Color lightSurfaceContainer = Color(0xFFF1E6D8);
  static const Color lightSurfaceHigh = Color(0xFFEBDDD0);
  static const Color lightSurfaceHighest = dustyPeach;
  static const Color lightBorder = Color(0xFFE4D5C6);
  static const Color lightOutline = Color(0xFFC7B2A0);
  static const Color lightTextPrimary = darkCocoa;
  static const Color lightTextSecondary = Color(0xFF6F5D56);

  // Dark theme surfaces & borders (derived from Dark Cocoa)
  static const Color darkBackground = Color(0xFF1F1816);
  static const Color darkSurface = Color(0xFF211A18);
  static const Color darkSurfaceLowest = Color(0xFF171210);
  static const Color darkSurfaceLow = Color(0xFF28201D);
  static const Color darkSurfaceContainer = Color(0xFF2E2421);
  static const Color darkSurfaceHigh = Color(0xFF3A2E2A);
  static const Color darkSurfaceHighest = darkCocoa;
  static const Color darkBorder = Color(0xFF423530);
  static const Color darkOutline = Color(0xFF6A5851);
  static const Color darkTextPrimary = warmCream;
  static const Color darkTextSecondary = dustyPeach;

  // Semantic feedback colors (harmonized with warm palette)
  static const Color successLight = Color(0xFF4E7A5B);
  static const Color successDark = Color(0xFF8FB89B);
  static const Color warningLight = Color(0xFFB8762C);
  static const Color warningDark = Color(0xFFE3B06B);
  static const Color errorLight = Color(0xFFAE463A);
  static const Color errorDark = Color(0xFFE58C81);
  static const Color infoLight = mutedPlum;
  static const Color infoDark = mutedPlumLight;
}

/// Custom semantic colors exposed via `Theme.of(context).extension<AppSemanticColors>()`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.terracottaAccent,
    required this.terracottaContainer,
    required this.peachTint,
    required this.plumAccent,
    required this.plumContainer,
    required this.cocoaInk,
    required this.cardBorder,
    required this.subtleShadow,
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color terracottaAccent;
  final Color terracottaContainer;
  final Color peachTint;
  final Color plumAccent;
  final Color plumContainer;
  final Color cocoaInk;
  final Color cardBorder;
  final Color subtleShadow;
  final Color success;
  final Color warning;
  final Color info;

  static const AppSemanticColors light = AppSemanticColors(
    terracottaAccent: AppColors.terracottaDeep,
    terracottaContainer: AppColors.dustyPeach,
    peachTint: AppColors.dustyPeachSoft,
    plumAccent: AppColors.mutedPlum,
    plumContainer: AppColors.mutedPlumSoft,
    cocoaInk: AppColors.darkCocoa,
    cardBorder: AppColors.lightBorder,
    subtleShadow: Color(0x14493B36),
    success: AppColors.successLight,
    warning: AppColors.warningLight,
    info: AppColors.infoLight,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    terracottaAccent: AppColors.terracottaLight,
    terracottaContainer: AppColors.terracottaDarkContainer,
    peachTint: AppColors.darkSurfaceHigh,
    plumAccent: AppColors.mutedPlumLight,
    plumContainer: AppColors.mutedPlumDarkContainer,
    cocoaInk: AppColors.warmCream,
    cardBorder: AppColors.darkBorder,
    subtleShadow: Color(0x3D000000),
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    info: AppColors.infoDark,
  );

  @override
  AppSemanticColors copyWith({
    Color? terracottaAccent,
    Color? terracottaContainer,
    Color? peachTint,
    Color? plumAccent,
    Color? plumContainer,
    Color? cocoaInk,
    Color? cardBorder,
    Color? subtleShadow,
    Color? success,
    Color? warning,
    Color? info,
  }) {
    return AppSemanticColors(
      terracottaAccent: terracottaAccent ?? this.terracottaAccent,
      terracottaContainer: terracottaContainer ?? this.terracottaContainer,
      peachTint: peachTint ?? this.peachTint,
      plumAccent: plumAccent ?? this.plumAccent,
      plumContainer: plumContainer ?? this.plumContainer,
      cocoaInk: cocoaInk ?? this.cocoaInk,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleShadow: subtleShadow ?? this.subtleShadow,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      terracottaAccent: Color.lerp(terracottaAccent, other.terracottaAccent, t)!,
      terracottaContainer:
          Color.lerp(terracottaContainer, other.terracottaContainer, t)!,
      peachTint: Color.lerp(peachTint, other.peachTint, t)!,
      plumAccent: Color.lerp(plumAccent, other.plumAccent, t)!,
      plumContainer: Color.lerp(plumContainer, other.plumContainer, t)!,
      cocoaInk: Color.lerp(cocoaInk, other.cocoaInk, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleShadow: Color.lerp(subtleShadow, other.subtleShadow, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

/// Convenience getter for reading semantic colors from `BuildContext`.
extension AppSemanticColorsX on BuildContext {
  AppSemanticColors get appColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppSemanticColors.dark
          : AppSemanticColors.light);
}
