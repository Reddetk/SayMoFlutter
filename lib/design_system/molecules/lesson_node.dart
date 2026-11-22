// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';

enum LessonKind { active, completed, locked }

/// A lesson on the home map.
///
/// Frame 660:1549: the active lesson is a 193 circle with a 128 px number, a
/// completed one is a 68 circle with a 32 px number over a 137x72 label box.
class LessonNode extends StatelessWidget {
  const LessonNode({super.key, required this.kind, required this.number,
      this.label = 'Занятие уже пройдено', this.onTap});
  final LessonKind kind;
  final String number;
  final String label;
  final VoidCallback? onTap;

  static const activeSize = 193.0;
  static const completedSize = 137.0;
  static const circleSize = 68.0;
  static const labelHeight = 148.0;
  static const labelBoxWidth = 137.0;
  static const labelBoxHeight = 72.0;
  static const lockedSize = 213.0;

  @override
  Widget build(BuildContext context) => switch (kind) {
    LessonKind.active => Semantics(button: true, onTap: onTap,
        child: GestureDetector(onTap: onTap, child: Container(
          key: const Key('lesson-active'),
          width: activeSize, height: activeSize,
          decoration: const BoxDecoration(
            color: FigmaTokens.colorStateLockedHover, shape: BoxShape.circle,
            boxShadow: AppShadows.control,
          ),
          child: Center(child: Text(number, style: TextStyle(
            fontFamily: AppTypography.inter, fontSize: FigmaTokens.fontSizeDisplay,
            height: 1, fontWeight: AppTypography.bold,
            letterSpacing: FigmaTokens.letterSpacingTight,
            color: FigmaTokens.colorButtonInverseText))),
        ))),
    LessonKind.completed => Semantics(button: true, onTap: onTap,
        child: GestureDetector(onTap: onTap, child: SizedBox(
          width: completedSize, height: labelHeight,
          child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Container(width: circleSize, height: circleSize,
              decoration: const BoxDecoration(
                color: FigmaTokens.colorButtonSecondaryBgDefault, shape: BoxShape.circle),
              child: Center(child: Text(number, style: TextStyle(
                fontFamily: AppTypography.inter, fontSize: FigmaTokens.fontSizeH2,
                height: 1, fontWeight: AppTypography.bold,
                color: FigmaTokens.colorButtonSecondaryText)))),
            const SizedBox(height: 8),
            Container(width: labelBoxWidth, height: labelBoxHeight,
              decoration: BoxDecoration(
                color: FigmaTokens.colorBackgroundSurface,
                borderRadius: BorderRadius.circular(FigmaTokens.radiusLg)),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Center(child: Text(label, textAlign: TextAlign.center,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTypography.inter, fontSize: FigmaTokens.fontSizeBody,
                  height: 1.5, color: FigmaTokens.colorButtonSecondaryText)))),
          ]),
        ))),
    LessonKind.locked => Semantics(button: true, onTap: onTap,
        child: GestureDetector(onTap: onTap, child: SizedBox(
          width: lockedSize, height: labelHeight,
          child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(key: const Key('lesson-locked-circle'),
              width: circleSize, height: circleSize,
              decoration: const BoxDecoration(
                color: FigmaTokens.colorStateLocked, shape: BoxShape.circle,
                boxShadow: AppShadows.control),
              child: Center(child: Text(number, style: TextStyle(
                fontFamily: AppTypography.inter, fontSize: FigmaTokens.fontSizeH2,
                height: 1, fontWeight: AppTypography.bold,
                color: FigmaTokens.colorButtonLockedText)))),
            const SizedBox(height: 8),
            Container(width: lockedSize, height: labelBoxHeight,
              decoration: BoxDecoration(
                color: FigmaTokens.colorBackgroundSurface,
                borderRadius: BorderRadius.circular(FigmaTokens.radiusLg)),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Center(child: Text(label, textAlign: TextAlign.start,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTypography.inter, fontSize: FigmaTokens.fontSizeBody,
                  height: 1.5, color: FigmaTokens.colorButtonLockedText)))),
          ]),
        ))),
  };
}
