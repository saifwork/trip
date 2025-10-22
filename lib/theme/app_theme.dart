import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkGreen = Color(0xFF123524);
  static const Color mediumGreen = Color(0xFF3E7B27);
  static const Color lightGreen = Color(0xFF85A947);
  static const Color backgroundGreen = Color(0xFFEFE3C2);

  static ThemeData get theme {
    return ThemeData(
      primaryColor: darkGreen,
      scaffoldBackgroundColor: backgroundGreen,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkGreen,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: mediumGreen,
        extendedTextStyle: TextStyle(color: backgroundGreen)
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mediumGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: mediumGreen, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(color: darkGreen),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightGreen.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
