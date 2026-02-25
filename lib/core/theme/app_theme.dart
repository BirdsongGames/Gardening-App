import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4A7043), // deep garden green
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF8F5F0),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF4A7043),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4A7043),
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF1E1E1E),
  );
}