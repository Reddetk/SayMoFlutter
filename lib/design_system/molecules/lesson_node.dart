// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';
import '../foundation/glow_pulse.dart';
import '../typography/app_text.dart';

enum LessonKind { active, completed, locked }

/// A lesson on the home map.
///
/// Frame 660:1549: the active lesson is a 193 circle with a 128 px number; a
/// completed or locked one is a 68 circle with a 32 px number. The component
/// frames still contain a "Занятие уже пройдено" caption, but the instances in
/// the frame hide it — the export shows circles only, and the caption appears as
/// feedback when the node is tapped. Here it stays as the semantics label, so a
/// screen reader still announces the state.
class LessonNode extends StatelessWidget {
  const LessonNode({super.key, required this.kind, required this.number,
      this.label = 'Занятие уже пройдено', this.onTap});
  final LessonKind kind;
  final String number;
  final String label;
  final VoidCallback? onTap;

  static const activeSize = 193.0;
  static const circleSize = 68.0;

  @override
  Widget build(BuildContext context) => switch (kind) {
    LessonKind.active => Semantics(button: true, label: 'Занятие $number',
        onTap: onTap,
        child: GestureDetector(onTap: onTap, child: GlowPulse(
          color: FigmaTokens.colorStateLockedHover,
          borderRadius: BorderRadius.circular(activeSize / 2),
          blurRadius: 30, spreadRadius: 2, maxAlpha: 0.16,
          child: Container(
            key: const Key('lesson-active'),
            width: activeSize, height: activeSize,
            decoration: const BoxDecoration(
              color: FigmaTokens.colorStateLockedHover, shape: BoxShape.circle,
              boxShadow: AppShadows.control,
            ),
            child: Center(child: AppText(number,
              variant: AppTextVariant.display, tone: AppTextTone.primary)),
          ),
        ))),
    LessonKind.completed => Semantics(button: true, label: label, onTap: onTap,
        child: GestureDetector(onTap: onTap, child: Container(
          width: circleSize, height: circleSize,
          decoration: const BoxDecoration(
            color: FigmaTokens.colorButtonSecondaryBgDefault, shape: BoxShape.circle),
          child: Center(child: Text(number,
            style: AppTypography.lessonNumber.copyWith(
                color: FigmaTokens.colorButtonSecondaryText)))))),
    LessonKind.locked => Semantics(button: true, label: label, onTap: onTap,
        child: GestureDetector(onTap: onTap, child: Container(
          key: const Key('lesson-locked-circle'),
          width: circleSize, height: circleSize,
          decoration: const BoxDecoration(
            color: FigmaTokens.colorStateLocked, shape: BoxShape.circle,
            boxShadow: AppShadows.control),
          child: Center(child: Text(number,
            style: AppTypography.lessonNumber.copyWith(
                color: FigmaTokens.colorButtonLockedText)))))),
  };
}
