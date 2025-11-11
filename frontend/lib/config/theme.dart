import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors based on the UI design
  static const Color primaryBeige = Color(0xFFF5F1E8);
  static const Color primaryBrown = Color(0xFFB8956A);
  static const Color darkBrown = Color(0xFF8B7355);
  static const Color lightBrown = Color(0xFFD4C4A8);
  static const Color textDark = Color(0xFF5C4A3A);
  static const Color textLight = Color(0xFF8B7355);
  static const Color white = Color(0xFFFFFFFF);

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryBrown,
      scaffoldBackgroundColor: primaryBeige,
      useMaterial3: true,
      
      colorScheme: ColorScheme.light(
        primary: primaryBrown,
        secondary: darkBrown,
        surface: white,
        onPrimary: white,
        onSecondary: white,
        onSurface: textDark,
      ),

      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: textDark,
        displayColor: textDark,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: primaryBeige,
        elevation: 0,
        iconTheme: IconThemeData(color: textDark),
        titleTextStyle: GoogleFonts.poppins(
          color: textDark,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBrown,
          foregroundColor: white,
          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 2,
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: primaryBrown, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        hintStyle: GoogleFonts.poppins(
          color: textLight,
          fontSize: 14,
        ),
      ),

      cardTheme: CardThemeData(
        color: white,
        elevation: 4,
        shadowColor: darkBrown.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
