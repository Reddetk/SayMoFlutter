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
    this.softWrap, this.overflow = TextOverflow.clip, this.semanticsLabel,
    this.boxHeight, this.boxAlignment, this.underline = false});
  final String data;
  final AppTextVariant variant;
  final AppTextTone tone;
  final TextAlign? textAlign;
  final int? maxLines;
  final bool? softWrap;

  /// Figma text boxes are not their line-height (the forgot-password title is a
  /// 74 px box holding a 40 px line). When set, the widget occupies this height
  /// and the line is centred inside it; the type role is untouched.
  final double? boxHeight;
  final AlignmentGeometry? boxAlignment;
  /// Frames disagree per instance (227:1974 underlined, 229:2677 not).
  final bool underline;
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
    final line = Text(data,
      style: style.copyWith(color: color,
          decoration: underline ? TextDecoration.underline : null,
          decorationColor: color), textAlign: textAlign,
      maxLines: maxLines, softWrap: softWrap, overflow: overflow, semanticsLabel: semanticsLabel);
    if (boxHeight == null) return Semantics(header: heading, child: line);
    return Semantics(header: heading, child: SizedBox(
      height: boxHeight,
      // Stack, not Align: the box fixes the height while the line keeps its
      // own width, so the caller's horizontal alignment still decides where the
      // text sits. The line may be taller than the exported box (509:756 is a
      // 69 px box holding two 40 px lines), and the frame lets it paint outside
      // — so the stack must not clip, or the second line loses its bottom.
      child: Stack(clipBehavior: Clip.none,
          alignment: boxAlignment ?? Alignment.center,
          children: [line]),
    ));
  }
}
