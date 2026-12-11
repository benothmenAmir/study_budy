import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFFFF8A00),
      onPrimary: Color(0xFF2B2B2B),
      primaryContainer: Color(0xFFFFEDE3),
      onPrimaryContainer: Color(0xFF4E2600),
      secondary: Color(0xFFFFC93C),
      onSecondary: Color(0xFF2B2B2B),
      secondaryContainer: Color(0xFFFFEFD2),
      onSecondaryContainer: Color(0xFF4E2600),
      tertiary: Color(0xFF4E2600),
      onTertiary: Color(0xFFFFFBF2),
      tertiaryContainer: Color(0xFFFFEDE3),
      onTertiaryContainer: Color(0xFF4E2600),
      error: Color(0xFFE53935),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFEDEA),
      onErrorContainer: Color(0xFF690006),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF2B2B2B),
      surfaceContainerHighest: Color(0xFFFFF5E4),
      onSurfaceVariant: Color(0xFF6B6B6B),
      outline: Color(0xFF8A7362),
      outlineVariant: Color(0xFFEADFD3),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF2B2B2B),
      onInverseSurface: Color(0xFFFFFBF2),
      inversePrimary: Color(0xFFFFC93C),
      surfaceTint: Color(0xFFFF8A00),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFFFFBF2),
      cardColor: Colors.white,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 36,
          height: 44 / 36,
          fontWeight: FontWeight.w700,
        ),
        headlineLarge: TextStyle(
          fontSize: 24,
          height: 32 / 24,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          height: 28 / 20,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          height: 24 / 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 22 / 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 24 / 16),
        bodyMedium: TextStyle(fontSize: 14, height: 20 / 14),
        labelLarge: TextStyle(
          fontSize: 14,
          height: 20 / 14,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: TextStyle(
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEADFD3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEADFD3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF8A00), width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFFF8A00),
          foregroundColor: const Color(0xFF2B2B2B),
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF8A00),
        brightness: Brightness.dark,
      ),
    );
  }
}
