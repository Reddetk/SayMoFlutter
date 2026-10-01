import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Сборка темы приложения из токенов.
///
/// Маппинг на Material TextTheme:
/// - displayLarge  -> Display
/// - headlineLarge  -> Heading/H1
/// - headlineMedium -> Heading/H2
/// - titleLarge     -> Heading/H3
/// - labelLarge     -> Label
/// - labelMedium    -> LabelMedium
/// - bodyLarge/bodyMedium -> Body
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.textOnPrimary,
          secondary: AppColors.green200,
          onSecondary: AppColors.textSecondary,
          error: AppColors.error,
          surface: AppColors.surface,
        ),
        textTheme: const TextTheme(
          displayLarge: AppTypography.display,
          headlineLarge: AppTypography.headingH1,
          headlineMedium: AppTypography.headingH2,
          titleLarge: AppTypography.headingH3,
          labelLarge: AppTypography.label,
          labelMedium: AppTypography.labelMedium,
          bodyLarge: AppTypography.body,
          bodyMedium: AppTypography.body,
        ),
      );
}
