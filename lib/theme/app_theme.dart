import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF007AFF);
  static const secondary = Color(0xFF5856D6);
  static const success = Color(0xFF34C759);
  static const orange = Color(0xFFFF9500);
  static const yellow = Color(0xFFFFD60A);
  static const red = Color(0xFFFF3B30);
  static const cyan = Color(0xFF00E5FF);
  static const teal = Color(0xFF00C9A7);

  static const lightBg = Color(0xFFF2F2F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceSecondary = Color(0xFFE5E5EA);
  static const lightText = Color(0xFF000000);

  static const darkBg = Color(0xFF0A0A0A);
  static const darkSurface = Color(0xFF1C1C1E);
  static const darkSurfaceSecondary = Color(0xFF2C2C2E);
  static const darkText = Color(0xFFFFFFFF);
}

class AppTheme {
  static TextTheme _buildTextTheme(Color textColor) {
    return TextTheme(
      displayLarge: GoogleFonts.syne(
        fontSize: 30, fontWeight: FontWeight.w800, color: textColor,
        letterSpacing: -0.5,
      ),
      displayMedium: GoogleFonts.syne(
        fontSize: 24, fontWeight: FontWeight.w700, color: textColor,
        letterSpacing: -0.5,
      ),
      displaySmall: GoogleFonts.syne(
        fontSize: 20, fontWeight: FontWeight.w700, color: textColor,
      ),
      headlineMedium: GoogleFonts.syne(
        fontSize: 18, fontWeight: FontWeight.w700, color: textColor,
      ),
      titleLarge: GoogleFonts.syne(
        fontSize: 16, fontWeight: FontWeight.w700, color: textColor,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14, fontWeight: FontWeight.w600, color: textColor,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w500, color: textColor,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14, fontWeight: FontWeight.w500, color: textColor,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12, fontWeight: FontWeight.w500, color: textColor,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 10, fontWeight: FontWeight.w700, color: textColor,
        letterSpacing: 1.2,
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.lightSurface,
        error: AppColors.red,
      ),
      textTheme: _buildTextTheme(AppColors.lightText),
      useMaterial3: true,
    );
  }

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.darkSurface,
        error: AppColors.red,
      ),
      textTheme: _buildTextTheme(AppColors.darkText),
      useMaterial3: true,
    );
  }
}

extension ContextTheme on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get surfaceSecondary => isDark
      ? AppColors.darkSurfaceSecondary
      : AppColors.lightSurfaceSecondary;

  Color get surfaceColor => isDark
      ? AppColors.darkSurface
      : AppColors.lightSurface;

  Color get textPrimary => isDark ? Colors.white : Colors.black;

  Color get textSecondary => isDark
      ? const Color(0xFF8E8E93)
      : const Color(0xFF6D6D72);

  Color get cardFill =>
      isDark ? const Color(0xFF151520) : AppColors.lightSurface;

  Color get cardBorderColor => isDark
      ? Colors.white.withValues(alpha: 0.06)
      : const Color(0xFFE5E5EA);

  Color get navPillFill =>
      isDark ? const Color(0xFF1C1C28) : const Color(0xFFF2F2F7);

  Color get navPillBorderColor => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.black.withValues(alpha: 0.08);
}
