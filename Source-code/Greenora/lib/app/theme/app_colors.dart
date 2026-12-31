import 'package:material_ui/material_ui.dart';

/// Semantic color palette for Greenora (light & dark).
abstract final class AppColors {
  // Brand / botanical palette
  static const Color forestGreen = Color(0xFF1B5E3A);
  static const Color sageGreen = Color(0xFF4F8A64);
  static const Color mintTint = Color(0xFFE6F2EA);
  static const Color warmLeaf = Color(0xFF8AB17D);
  static const Color terracotta = Color(0xFFC86D4B);

  // Light neutrals
  static const Color lightBackground = Color(0xFFF7F9F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF3EF);
  static const Color lightBorder = Color(0xFFDCE5DF);
  static const Color lightTextPrimary = Color(0xFF16241C);
  static const Color lightTextSecondary = Color(0xFF56685E);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF101914);
  static const Color darkSurface = Color(0xFF17241C);
  static const Color darkSurfaceVariant = Color(0xFF203127);
  static const Color darkBorder = Color(0xFF2C4034);
  static const Color darkTextPrimary = Color(0xFFEAF2EC);
  static const Color darkTextSecondary = Color(0xFFA2B5A9);

  // Semantic feedback
  static const Color success = Color(0xFF2E7D4F);
  static const Color warning = Color(0xFFD98A2B);
  static const Color error = Color(0xFFC44536);
  static const Color info = Color(0xFF3A7CA5);
}
