import 'package:flutter/material.dart';

class AppTheme {
  // البرتقالي الغامق
  static const Color deepOrange = Color(0xFFC84B00);
  static const Color deepOrangeAccent = Color(0xFFE65A00);

  // السكني الغامق (أفتح بصرياً من البرتقالي الغامق)
  static const Color slateBackground = Color(0xFF2E3136);
  static const Color slateSurface = Color(0xFF3A3E45);
  static const Color slateBorder = Color(0x26FFFFFF);

  static const Color textPrimary = Color(0xFFF4F5F7);
  static const Color textSecondary = Color(0xFFB5BAC2);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: slateBackground,
      colorScheme: const ColorScheme.dark(
        primary: deepOrange,
        secondary: deepOrangeAccent,
        surface: slateSurface,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      fontFamily: 'Cairo', // اختياري، ممتاز للعربي RTL
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.16),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: slateBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: slateBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: deepOrange, width: 1.5),
        ),
      ),
    );
  }
}