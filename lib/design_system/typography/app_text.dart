// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';

enum AppTextVariant { display, h1, h2, h3, label, labelMedium, body }
enum AppTextTone { primary, secondary, inverse, error }

/// Typography and color are semantic variants, not arbitrary style overrides.
class AppText extends StatelessWidget {
  const AppText(this.data, {super.key, this.variant = AppTextVariant.body,
    this.tone = AppTextTone.primary, this.textAlign, this.maxLines,
    this.softWrap, this.overflow = TextOverflow.clip, this.semanticsLabel});
  final String data;
  final AppTextVariant variant;
  final AppTextTone tone;
  final TextAlign? textAlign;
  final int? maxLines;
  final bool? softWrap;
  final TextOverflow overflow;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final style = switch (variant) {
      AppTextVariant.display => theme.displayLarge ?? AppTypography.display,
      AppTextVariant.h1 => theme.headlineLarge ?? AppTypography.headingH1,
      AppTextVariant.h2 => theme.headlineMedium ?? AppTypography.headingH2,
      AppTextVariant.h3 => theme.titleLarge ?? AppTypography.headingH3,
      AppTextVariant.label => theme.labelLarge ?? AppTypography.label,
      AppTextVariant.labelMedium => theme.labelMedium ?? AppTypography.labelMedium,
      AppTextVariant.body => theme.bodyMedium ?? AppTypography.body,
    };
    final color = switch (tone) {
      AppTextTone.primary => FigmaTokens.colorTextPrimary,
      AppTextTone.secondary => FigmaTokens.colorTextSecondary,
      AppTextTone.inverse => FigmaTokens.colorTextInverse,
      AppTextTone.error => FigmaTokens.colorTextError,
    };
    final heading = variant == AppTextVariant.h1 || variant == AppTextVariant.h2 || variant == AppTextVariant.h3;
    return Semantics(header: heading, child: Text(data,
      style: style.copyWith(color: color), textAlign: textAlign,
      maxLines: maxLines, softWrap: softWrap, overflow: overflow, semanticsLabel: semanticsLabel));
  }
}
