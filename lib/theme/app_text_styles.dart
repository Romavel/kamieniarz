import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle spectral({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.spectral(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle ibmSans({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
  }) =>
      GoogleFonts.ibmPlexSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
      );

  static TextStyle ibmMono({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
    double? height,
  }) =>
      GoogleFonts.ibmPlexMono(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  // Named styles
  static TextStyle get screenTitle =>
      spectral(size: 26, weight: FontWeight.w600);

  static TextStyle get screenSubtitle =>
      ibmSans(size: 12.5, color: AppColors.textMuted);

  static TextStyle get statNumber => spectral(
        size: 26,
        weight: FontWeight.w600,
        color: Color(0xFFF4EFE7),
      );

  static TextStyle get statNumberMd => spectral(
        size: 22,
        weight: FontWeight.w600,
        color: Color(0xFFF4EFE7),
      );

  static TextStyle get statLabel => ibmMono(
        size: 9.5,
        weight: FontWeight.w400,
        color: Color(0xFFB89A63),
        letterSpacing: 0.1,
      );

  static TextStyle get cardTitle =>
      ibmSans(size: 15, weight: FontWeight.w600);

  static TextStyle get cardBody =>
      ibmSans(size: 13.5, color: AppColors.textSecondary);

  static TextStyle get codeSmall =>
      ibmMono(size: 11, color: AppColors.textMuted);

  static TextStyle get priceLarge =>
      spectral(size: 17, weight: FontWeight.w600);

  static TextStyle get sectionLabel =>
      ibmMono(size: 10.5, letterSpacing: 0.07, color: AppColors.textMuted);

  static TextStyle get buttonLabel =>
      ibmSans(size: 14, weight: FontWeight.w600);

  static TextStyle get chipLabel =>
      ibmSans(size: 12.5, weight: FontWeight.w500);
}
