// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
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
      // The design is a 390x844 mobile frame. Material picks a platform
      // density (compact on desktop/web), which shaves 8 px off every control
      // and makes a designed 56 px button render 48 in the browser.
      visualDensity: VisualDensity.standard,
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
    ).apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary),
      // Platform-native navigation motion. The design frames do not specify a
      // transition, so the app uses the convention of each platform instead of
      // an invented effect: iOS/macOS slide, Android zooms, desktop/web zooms.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
      }),
    );
  }
}
