import 'package:material_ui/material_ui.dart';

/// Color tokens for PocketTrack's light and dark themes.
class AppColors {
  const AppColors._();

  // Brand & Primary
  static const Color primary = Color(0xFF0F766E); // Deep Emerald Teal
  static const Color primaryDark = Color(0xFF2DD4BF);
  static const Color secondary = Color(0xFF1D4ED8); // Crisp Finance Blue
  static const Color secondaryDark = Color(0xFF60A5FA);

  // Semantic Finance Colors
  static const Color income = Color(0xFF15803D);
  static const Color expense = Color(0xFFDC2626);
  static const Color investment = Color(0xFF7C3AED);
  static const Color savings = Color(0xFF0284C7);

  // Light Surfaces
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF2F6);
  static const Color lightOutline = Color(0xFFD0D7DE);

  // Dark Surfaces
  static const Color darkBackground = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF161B22);
  static const Color darkSurfaceVariant = Color(0xFF21262D);
  static const Color darkOutline = Color(0xFF30363D);
}
