import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextTheme textTheme({required bool isDark}) {
    final baseColor = isDark ? Colors.white : AppColors.navy;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    // Display/headings: Manrope. Body: Inter.
    TextStyle display(
      double size,
      FontWeight weight, {
      Color? color,
      double? height,
      double? letterSpacing,
    }) {
      return GoogleFonts.manrope(
        fontSize: size,
        fontWeight: weight,
        color: color ?? baseColor,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    TextStyle body(
      double size,
      FontWeight weight, {
      Color? color,
      double? height,
      double? letterSpacing,
    }) {
      return GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color ?? baseColor,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    return TextTheme(
      displayLarge: display(
        32,
        FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.5,
      ),
      displayMedium: display(
        28,
        FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.3,
      ),
      displaySmall: display(24, FontWeight.w700, height: 1.25),
      headlineLarge: display(22, FontWeight.w700, height: 1.3),
      headlineMedium: display(20, FontWeight.w700, height: 1.3),
      headlineSmall: display(18, FontWeight.w700, height: 1.3),
      titleLarge: display(16, FontWeight.w700, height: 1.4),
      titleMedium: body(15, FontWeight.w600, height: 1.4),
      titleSmall: body(14, FontWeight.w600, height: 1.4),
      bodyLarge: body(16, FontWeight.w400, height: 1.5),
      bodyMedium: body(14, FontWeight.w400, height: 1.5),
      bodySmall: body(12, FontWeight.w400, height: 1.5, color: secondary),
      labelLarge: body(14, FontWeight.w600, height: 1.2),
      labelMedium: body(12, FontWeight.w600, height: 1.2),
      labelSmall: body(11, FontWeight.w500, height: 1.2, color: secondary),
    );
  }
}
