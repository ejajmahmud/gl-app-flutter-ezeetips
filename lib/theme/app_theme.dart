// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Premium Black & Grey Color Palette
  static const _pureBlack = Color(0xFF000000);
  static const _richBlack = Color(0xFF121212);
  static const _darkGrey = Color(0xFF1C1C1E);
  static const _mediumGrey = Color(0xFF2C2C2E);
  static const _lightGrey = Color(0xFF3A3A3C);
  static const _accentGrey = Color(0xFF5A5A5C);
  static const _softGrey = Color(0xFF8E8E93);
  static const _silverGrey = Color(0xFFAEAEB2);
  static const _brightAccent = Color(0xFF00D9FF);
  static const _secondaryAccent = Color(0xFF00B8D4);

  static ThemeData get lightTheme {
    final scheme = ColorScheme.light(
      primary: _darkGrey,
      secondary: _mediumGrey,
      surface: _silverGrey,
      surfaceContainerHighest: const Color(0xFFE5E5E7),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: _richBlack,
      error: const Color(0xFFD32F2F),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: _richBlack,
        displayColor: _richBlack,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shadowColor: _pureBlack.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: _silverGrey.withValues(alpha: 0.1), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFE5E5E7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _darkGrey.withValues(alpha: 0.3), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selectedColor: _darkGrey,
        backgroundColor: const Color(0xFFE5E5E7),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(
        color: _silverGrey.withValues(alpha: 0.2),
        thickness: 1,
        space: 24,
      ),
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.dark(
      primary: _brightAccent,
      secondary: _secondaryAccent,
      surface: _darkGrey,
      surfaceContainerHighest: _mediumGrey,
      onPrimary: _pureBlack,
      onSecondary: _pureBlack,
      onSurface: Colors.white,
      error: const Color(0xFFFF5252),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: _pureBlack,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: _richBlack,
        shadowColor: _pureBlack.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: _lightGrey.withValues(alpha: 0.2), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _brightAccent.withValues(alpha: 0.5), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        labelStyle: TextStyle(color: _softGrey),
        hintStyle: TextStyle(color: _accentGrey),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selectedColor: _brightAccent,
        backgroundColor: _mediumGrey,
        side: BorderSide.none,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      dividerTheme: DividerThemeData(
        color: _lightGrey.withValues(alpha: 0.3),
        thickness: 1,
        space: 24,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _richBlack,
        indicatorColor: _brightAccent.withValues(alpha: 0.2),
        elevation: 0,
        height: 65,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _brightAccent,
          foregroundColor: _pureBlack,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _brightAccent,
          side: BorderSide(color: _brightAccent.withValues(alpha: 0.5), width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
