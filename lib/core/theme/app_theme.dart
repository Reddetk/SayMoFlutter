import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light => build();
  /// Tests bypass runtime font downloads; app builds use Inter and Onest.
  static ThemeData build({bool loadFonts = true}) {
    TextStyle inter(TextStyle style) => loadFonts ? GoogleFonts.inter(textStyle: style) : style;
    TextStyle onest(TextStyle style) => loadFonts ? GoogleFonts.onest(textStyle: style) : style;
    final base = ThemeData(
      useMaterial3: true, scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary, onPrimary: AppColors.textOnPrimary,
        secondary: AppColors.green200, onSecondary: AppColors.textPrimary,
        error: AppColors.error, surface: AppColors.surface,
      ),
    );
    return base.copyWith(textTheme: base.textTheme.copyWith(
      displayLarge: inter(AppTypography.display),
      headlineLarge: onest(AppTypography.headingH1),
      headlineMedium: onest(AppTypography.headingH2),
      titleLarge: inter(AppTypography.headingH3),
      labelLarge: inter(AppTypography.label),
      labelMedium: inter(AppTypography.labelMedium),
      bodyLarge: inter(AppTypography.body),
      bodyMedium: inter(AppTypography.body),
    ).apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary));
  }
}
