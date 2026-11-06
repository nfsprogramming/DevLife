import 'package:flutter/material.dart';

class AppColors {
  // Brand accents
  static const Color lime = Color(0xFFD4F06B); // Electric neon lime
  static const Color limeLight = Color(0xFFE4F898);
  static const Color limeDark = Color(0xFFA6C438);

  // Light theme neutrals
  static const Color ink = Color(0xFF111111); // Deep obsidian black
  static const Color backgroundLight = Color(0xFFF4F4F1); // Warm paper canvas
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color mutedLight = Color(0xFF6B6B73);
  static const Color lineLight = Color(0xFFEEEEE9);
  static const Color cardBorderLight = Color(0xFFE6E6E1);

  // Dark theme neutrals
  static const Color backgroundDark = Color(0xFF141512); // Deep obsidian
  static const Color surfaceDark = Color(0xFF1E1F1A);
  static const Color surfaceCardDark = Color(0xFF252620);
  static const Color mutedDark = Color(0xFF9E9EA6);
  static const Color lineDark = Color(0xFF2E2F29);
  static const Color textDark = Color(0xFFEDEDEA);

  // Semantic status colors
  static const Color statusLive = Color(0xFF22C55E);
  static const Color statusBuilding = Color(0xFFEAB308);
  static const Color statusDown = Color(0xFFEF4444);
  static const Color statusNotSet = Color(0xFF9CA3AF);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      colorScheme: const ColorScheme.light(
        primary: AppColors.ink,
        secondary: AppColors.lime,
        surface: AppColors.surfaceLight,
        onPrimary: AppColors.lime,
        onSecondary: AppColors.ink,
        onSurface: AppColors.ink,
      ),
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.ink),
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.lineLight, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceLight,
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.backgroundLight,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lime,
        secondary: AppColors.lime,
        surface: AppColors.surfaceDark,
        onPrimary: AppColors.ink,
        onSecondary: AppColors.ink,
        onSurface: AppColors.textDark,
      ),
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.textDark),
        titleTextStyle: TextStyle(
          color: AppColors.textDark,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.lineDark, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceDark,
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceDark,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        },
      ),
    );
  }
}
