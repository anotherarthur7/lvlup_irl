import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: const Color(0xFF9B7BFF),
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF8F9FF),
    cardColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF9B7BFF),
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFF2D2A3A)),
      bodyMedium: TextStyle(color: Color(0xFF6B6A7A)),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    primaryColor: const Color(0xFFB69BFF),
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF12121A),
    cardColor: const Color(0xFF1E1E2B),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1E2B),
      foregroundColor: Color(0xFFF0F0FA),
      centerTitle: true,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFFF0F0FA)),
      bodyMedium: TextStyle(color: Color(0xFFA5A5B8)),
    ),
  );
}