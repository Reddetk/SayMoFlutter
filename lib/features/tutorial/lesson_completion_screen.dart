// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import '../../design_system/typography/app_text.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:6878, 390 x 844.
///
/// The lesson-01 text plus the coach mark in its smaller exported form:
/// 319x136 at 36/354 with the text at 56/386 and chevrons at 56/412 and 293/400.
class LessonCompletionScreen extends StatelessWidget {
  const LessonCompletionScreen({super.key, this.onBack, this.onPrevHint,
      this.onNextHint});
  final VoidCallback? onBack, onPrevHint, onNextHint;

  static const lessonTitle = 'Занятие №1';
  static const popupText =
      'Просмотрите занятие, выполните задания, записав ответы на бумаге';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      Positioned(left: 24, top: 32, child: Semantics(
        button: true, label: 'Назад',
        child: GestureDetector(
          key: const Key('completion-back'),
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: const AppIcon(AppIconKind.chevronLeft),
        ),
      )),
      const Positioned(left: 24, top: 80, child: SizedBox(width: 342,
        child: AppText(lessonTitle, variant: AppTextVariant.h2))),
      const Positioned(left: 25, top: 165, child: SizedBox(width: 343,
        child: AppText(TrialLessonScreen.taskOne, variant: AppTextVariant.body))),
      Positioned(left: 36, top: 354, child: TutorialPopup(
        text: popupText, width: 319, height: 136,
        textLeft: 20, textTop: 32, textWidth: 221,
        prevLeft: 20, nextLeft: 257, buttonTop: 58, nextTop: 46,
        onPrev: onPrevHint, onNext: onNextHint)),
    ]))),
  );
}
