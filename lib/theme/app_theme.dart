import 'package:flutter/material.dart';

class AppThemeColors {
  static const Color pine = Color(0xFF0F4C5C);
  static const Color coral = Color(0xFFD26A4C);
  static const Color mint = Color(0xFF2F7F66);
  static const Color rose = Color(0xFFB44C43);
  static const Color sand = Color(0xFFF4EFE7);
  static const Color ink = Color(0xFF1F2933);
  static const Color card = Colors.white;
  static const Color border = Color(0xFFE6DED3);
}

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppThemeColors.pine,
      brightness: Brightness.light,
      primary: AppThemeColors.pine,
      secondary: AppThemeColors.coral,
      surface: AppThemeColors.card,
      error: AppThemeColors.rose,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppThemeColors.sand,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppThemeColors.ink,
        ),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppThemeColors.ink,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppThemeColors.ink,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppThemeColors.ink,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          color: AppThemeColors.ink,
          height: 1.3,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          color: AppThemeColors.ink.withOpacity(0.82),
          height: 1.35,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppThemeColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: AppThemeColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white.withOpacity(0.96),
        indicatorColor: AppThemeColors.pine.withOpacity(0.14),
        labelTextStyle: MaterialStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(MaterialState.selected);
          return TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: AppThemeColors.ink,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppThemeColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppThemeColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppThemeColors.pine,
            width: 1.4,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        side: const BorderSide(color: AppThemeColors.border),
        selectedColor: AppThemeColors.pine.withOpacity(0.12),
        labelStyle: const TextStyle(
          color: AppThemeColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppThemeColors.coral,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppThemeColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}



