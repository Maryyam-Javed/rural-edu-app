import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central color palette, adapted from the approved Praktika-inspired
/// design system (purple / yellow / coral accents, dark auth screens,
/// warm off-white content surfaces).
class AppColors {
  AppColors._();

  // Backgrounds
  static const Color bgLight = Color(0xFFFAF9F6);
  static const Color bgDark = Color(0xFF1A1A1A);
  static const Color bgDarkCard = Color(0xFF2A2A2A);
  static const Color border = Color(0xFFE5E2D9);

  // Purple family (primary accent, math / general)
  static const Color purple50 = Color(0xFFEDE6FB);
  static const Color purple400 = Color(0xFF7F77DD);
  static const Color purple600 = Color(0xFF534AB7);
  static const Color purple900 = Color(0xFF211A45);

  // Coral family (secondary accent, science)
  static const Color coral50 = Color(0xFFFDEDE7);
  static const Color coral400 = Color(0xFFD85A30);
  static const Color coral600 = Color(0xFF993C1D);
  static const Color coral900 = Color(0xFF4A1B0C);

  // Yellow (CTA / highlight)
  static const Color yellow50 = Color(0xFFFFF8D6);
  static const Color yellow400 = Color(0xFFF0E14A);
  static const Color yellow600 = Color(0xFF854F0B);

  // Green (success / synced)
  static const Color green50 = Color(0xFFE5F5EA);
  static const Color green400 = Color(0xFF639922);
  static const Color green600 = Color(0xFF3B6D11);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF5F5E5A);
  static const Color textMuted = Color(0xFF9A9A9A);

  /// Rotating palette used for course/subject avatars so each subject
  /// gets a consistent, distinct color.
  static const List<Color> subjectColors = [
    purple400,
    coral400,
    Color(0xFF1D9E75), // teal
    Color(0xFFEF9F27), // amber
  ];
}

class AppTheme {
  AppTheme._();

  static TextTheme get _textTheme => TextTheme(
        displayLarge: GoogleFonts.poppins(
            fontSize: 32, fontWeight: FontWeight.w600, height: 1.2),
        headlineMedium: GoogleFonts.poppins(
            fontSize: 24, fontWeight: FontWeight.w600, height: 1.25),
        titleLarge: GoogleFonts.poppins(
            fontSize: 20, fontWeight: FontWeight.w600, height: 1.3),
        titleMedium: GoogleFonts.poppins(
            fontSize: 16, fontWeight: FontWeight.w600, height: 1.3),
        bodyLarge: GoogleFonts.inter(fontSize: 15, height: 1.5),
        bodyMedium: GoogleFonts.inter(fontSize: 14, height: 1.5),
        bodySmall: GoogleFonts.inter(
            fontSize: 12, height: 1.4, color: AppColors.textSecondary),
        labelLarge: GoogleFonts.poppins(
            fontSize: 15, fontWeight: FontWeight.w500),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgLight,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.purple600,
          primary: AppColors.purple600,
          secondary: AppColors.coral400,
          surface: AppColors.bgLight,
        ),
        textTheme: _textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bgLight,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: _textTheme.titleLarge,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.yellow400,
            foregroundColor: AppColors.textPrimary,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100)),
            textStyle: _textTheme.labelLarge,
            elevation: 0,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100)),
            textStyle: _textTheme.labelLarge,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.purple400, width: 1.5),
          ),
        ),
      );
}

/// Standard pill-radius used across cards and buttons.
const double kPillRadius = 100;
const double kCardRadius = 20;
