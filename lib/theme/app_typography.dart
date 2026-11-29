import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.archivo(
        fontSize: 46,
        fontWeight: FontWeight.w700,
        height: 0.98,
        letterSpacing: -1,
      ),
      displayMedium: GoogleFonts.archivo(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.04,
        letterSpacing: -0.6,
      ),
      headlineLarge: GoogleFonts.archivo(
        fontSize: 27,
        fontWeight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -0.3,
      ),
      headlineMedium: GoogleFonts.archivo(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        height: 1.15,
      ),
      titleLarge: GoogleFonts.archivo(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      titleMedium: GoogleFonts.ibmPlexSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      bodyLarge: GoogleFonts.ibmPlexSans(fontSize: 16, height: 1.5),
      bodyMedium: GoogleFonts.ibmPlexSans(fontSize: 14, height: 1.5),
      bodySmall: GoogleFonts.ibmPlexSans(fontSize: 12.5, height: 1.45),
      labelLarge: GoogleFonts.ibmPlexSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: GoogleFonts.ibmPlexSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      labelSmall: GoogleFonts.ibmPlexSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    ).apply(bodyColor: AppColors.texte, displayColor: AppColors.texte);
  }

  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.archivo(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.texte,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.ibmPlexSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.texte,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle mono(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.texte2,
      letterSpacing: letterSpacing,
    );
  }
}
