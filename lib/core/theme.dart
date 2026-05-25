import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color sereneGreen = Color(0xFF003D2B);
  static const Color sereneCream = Color(0xFFF9F9F5);
  static const Color cardLight = Colors.white;
  static const Color primaryFixed = Color(0xFFB7EFD4);
  static const Color secondaryFixed = Color(0xFFFDD184);
  static const Color textOnPrimary = Colors.white;
  static const Color textOnCream = Color(0xFF003D2B);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sereneGreen,
        surface: AppColors.sereneCream,
        primary: AppColors.sereneGreen,
        secondary: AppColors.secondaryFixed,
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          color: AppColors.textOnCream,
        ),
        titleLarge: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          color: AppColors.textOnCream,
        ),
      ),
      scaffoldBackgroundColor: AppColors.sereneCream,
    );
  }
}
