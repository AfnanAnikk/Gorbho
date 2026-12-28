import 'package:flutter/material.dart';

/// Brand colors and theme configuration for Gorbho (Light + Dark).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFA783D4);
  static const Color primaryDarkMode = Color(0xFFB492DF);
  static const Color primaryDeep = Color(0xFF7D58B0);
  static const Color primarySoft = Color(0xFFF3EFF8);
  static const Color background = Colors.white;
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF1A1625);
  static const Color textSecondary = Color(0xFF6B6578);
  static const Color border = Color(0xFFE7E2F0);
}

/// Adaptive color palette resolved from the current [ThemeData.brightness].
class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.softSurface,
    required this.fieldFill,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMid,
    required this.brandPurple,
    required this.linkPurple,
    required this.subtleShadow,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color softSurface;
  final Color fieldFill;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMid;
  final Color brandPurple;
  final Color linkPurple;
  final Color subtleShadow;

  static const AppPalette light = AppPalette(
    isDark: false,
    background: Colors.white,
    surface: Colors.white,
    softSurface: Color(0xFFF3EFF8),
    fieldFill: Color(0xFFF8F6FC),
    border: Color(0xFFE7E2F0),
    textPrimary: Color(0xFF1A1625),
    textSecondary: Color(0xFF6B6578),
    textMid: Color(0xFF453F52),
    brandPurple: Color(0xFFA783D4),
    linkPurple: Color(0xFF926CC2),
    subtleShadow: Color(0x0D000000),
  );

  static const AppPalette dark = AppPalette(
    isDark: true,
    background: Color(0xFF131019),
    surface: Color(0xFF1D1826),
    softSurface: Color(0xFF262032),
    fieldFill: Color(0xFF1F1A29),
    border: Color(0xFF342C44),
    textPrimary: Color(0xFFF5F2FA),
    textSecondary: Color(0xFFA8A0B5),
    textMid: Color(0xFFC4BDD0),
    brandPurple: Color(0xFFB492DF),
    linkPurple: Color(0xFFC4A8EA),
    subtleShadow: Color(0x33000000),
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.primaryDeep,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSurface: AppColors.textPrimary,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.white,
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryDarkMode,
      primary: AppColors.primaryDarkMode,
      secondary: AppColors.primary,
      surface: AppPalette.dark.surface,
      onPrimary: const Color(0xFF131019),
      onSurface: AppPalette.dark.textPrimary,
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppPalette.dark.background,
    );
  }
}
