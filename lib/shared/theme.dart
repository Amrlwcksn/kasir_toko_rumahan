import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Classic Java Steel Palette
  static const Color primaryColor = Color(0xFF455A64); // Steel Blue-Gray
  static const Color accentColor = Color(0xFF2E7D32); // Java Green
  static const Color backgroundColor = Color(
    0xFFD1D9E1,
  ); // Classic Window Background
  static const Color surfaceColor = Color(0xFFECEFF1); // Lighter Gray Surface
  static const Color textMain = Color(0xFF263238);
  static const Color textMuted = Color(0xFF546E7A);

  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        surface: surfaceColor,
        error: Color(0xFFC62828),
      ),
      textTheme: GoogleFonts.notoSansTextTheme(ThemeData.light().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.notoSans(
              color: textMain,
              fontWeight: FontWeight.bold,
            ),
            displayMedium: GoogleFonts.notoSans(
              color: textMain,
              fontWeight: FontWeight.bold,
            ),
            titleLarge: GoogleFonts.notoSans(
              color: textMain,
              fontWeight: FontWeight.bold,
            ),
          ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: const BorderSide(color: Color(0xFF90A4AE), width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFCFD8DC),
          foregroundColor: textMain,
          elevation: 4,
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(0),
            side: const BorderSide(color: Color(0xFF455A64), width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            inherit: true,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: Color(0xFF455A64), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: Color(0xFF90A4AE), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(0),
          borderSide: const BorderSide(color: Color(0xFF455A64), width: 2.5),
        ),
      ),
      dividerTheme: const DividerThemeData(
        thickness: 2,
        color: Color(0xFF90A4AE),
      ),
    );
  }
}
