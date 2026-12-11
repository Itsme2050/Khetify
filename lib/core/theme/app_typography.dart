import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  // Display
  static TextStyle get displayLarge => GoogleFonts.notoSans(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
      );
  static TextStyle get displayMedium => GoogleFonts.notoSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.25,
      );
  static TextStyle get displaySmall => GoogleFonts.notoSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  // Headlines
  static TextStyle get headlineLarge => GoogleFonts.notoSans(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.3,
      );
  static TextStyle get headlineMedium => GoogleFonts.notoSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
      );
  static TextStyle get headlineSmall => GoogleFonts.notoSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  // Titles
  static TextStyle get titleLarge => GoogleFonts.notoSans(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );
  static TextStyle get titleMedium => GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.4,
      );
  static TextStyle get titleSmall => GoogleFonts.notoSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.1,
      );

  // Body
  static TextStyle get bodyLarge => GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );
  static TextStyle get bodyMedium => GoogleFonts.notoSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );
  static TextStyle get bodySmall => GoogleFonts.notoSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.25,
      );

  // Labels
  static TextStyle get labelLarge => GoogleFonts.notoSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.1,
      );
  static TextStyle get labelMedium => GoogleFonts.notoSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.5,
      );
  static TextStyle get labelSmall => GoogleFonts.notoSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0.5,
      );

  // Special - Large touch-friendly buttons
  static TextStyle get buttonLarge => GoogleFonts.notoSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.5,
      );
  static TextStyle get buttonMedium => GoogleFonts.notoSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.25,
      );

  // Hindi font support
  static TextStyle get hindiDisplay => GoogleFonts.notoSansDevanagari(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );
  static TextStyle get hindiBody => GoogleFonts.notoSansDevanagari(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  // Tamil font support
  static TextStyle get tamilDisplay => GoogleFonts.notoSansTamil(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );
  static TextStyle get tamilBody => GoogleFonts.notoSansTamil(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );
}
