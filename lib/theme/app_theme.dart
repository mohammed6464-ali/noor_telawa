import 'package:flutter/material.dart';

class AppTheme {
  // ===== COLORS =====
  static const primaryGreen = Color(0xFF1F4F4A);
  static const lightGreen = Color(0xFF9CD6A0);

  // ===== LIGHT THEME =====
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF6F6F6),
    primaryColor: primaryGreen,
    fontFamily: 'Tajawal',

    colorScheme: ColorScheme.light(
      primary: primaryGreen,
      secondary: lightGreen,
      background: const Color(0xFFF6F6F6),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: primaryGreen,
      elevation: 0,
    ),

    cardColor: Colors.white,
  );

  // ===== DARK THEME =====
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212),
    primaryColor: primaryGreen,
    fontFamily: 'Tajawal',

    colorScheme: ColorScheme.dark(
      primary: primaryGreen,
      secondary: lightGreen,
      background: const Color(0xFF121212),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1A1A1A),
      foregroundColor: Colors.white,
      elevation: 0,
    ),

    cardColor: const Color(0xFF1E1E1E),
  );
}
