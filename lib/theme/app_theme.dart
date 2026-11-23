import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light palette matching SmartCampus Eco-Monitor design
  static const Color bgLight = Color(0xFFF5F8FC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFEEF4FC);
  static const Color surfaceSoftBlue = Color(0xFFEAF3FD);
  static const Color borderLight = Color(0xFFE8EEF5);

  // Dark palette for dark mode toggle in Profile
  static const Color bgDark = Color(0xFF0B1320);
  static const Color cardDark = Color(0xFF131E30);
  static const Color surfaceTintDark = Color(0xFF1B2940);
  static const Color borderDark = Color(0xFF22324B);

  // Brand & Accents
  static const Color navyDark = Color(0xFF0D1B2A);
  static const Color navyCard = Color(0xFF101F33);
  static const Color tealPrimary = Color(0xFF0E7490);
  static const Color tealDark = Color(0xFF0B5F75);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color cyanBright = Color(0xFF29B6F6);
  static const Color cyanSoft = Color(0xFFD9F3FF);

  // Text
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF64748B);

  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textMutedDark = Color(0xFF94A3B8);

  // Semantic
  static const Color success = Color(0xFF0E7490);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
}

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bgLight,
      colorScheme: const ColorScheme.light(
        primary: AppColors.tealPrimary,
        secondary: AppColors.cyanAccent,
        surface: AppColors.cardLight,
        onPrimary: Colors.white,
        onSecondary: AppColors.navyDark,
        onSurface: AppColors.textPrimaryLight,
      ),
      fontFamily: 'Segoe UI',
      cardColor: AppColors.cardLight,
      dividerColor: AppColors.borderLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgLight,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyanAccent,
        secondary: AppColors.tealPrimary,
        surface: AppColors.cardDark,
        onPrimary: AppColors.navyDark,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimaryDark,
      ),
      fontFamily: 'Segoe UI',
      cardColor: AppColors.cardDark,
      dividerColor: AppColors.borderDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}

extension ThemeContextExt on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bgColor => isDark ? AppColors.bgDark : AppColors.bgLight;
  Color get cardColor => isDark ? AppColors.cardDark : AppColors.cardLight;
  Color get softSurface =>
      isDark ? AppColors.surfaceTintDark : AppColors.surfaceTint;
  Color get borderColor =>
      isDark ? AppColors.borderDark : AppColors.borderLight;
  Color get textPrimary =>
      isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  Color get textSecondary =>
      isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  Color get textMuted =>
      isDark ? AppColors.textMutedDark : AppColors.textMutedLight;
}

BoxDecoration ecoCardDecoration(BuildContext context, {double radius = 22}) {
  final dark = context.isDark;
  return BoxDecoration(
    color: context.cardColor,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: dark ? AppColors.borderDark : AppColors.borderLight,
      width: 1,
    ),
    boxShadow: dark
        ? null
        : const [
            BoxShadow(
              color: Color(0x080F172A),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
  );
}
