// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/back_chevron.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import '../../design_system/typography/app_text.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:6999, 390 x 844.
class SubmitAnswerScreen extends StatelessWidget {
  const SubmitAnswerScreen({super.key, this.onBack, this.onPrevHint,
      this.onNextHint, this.onHint, this.onAttach});
  final VoidCallback? onBack, onPrevHint, onNextHint, onHint, onAttach;

  static const lessonTitle = 'Занятие №1';
  static const popupText = 'Когда выполните задание, сфотографируйте его, '
      'нажмите на значок скрепки и отправьте фото ответа';

  static const _popupLeft = 6.0;
  static const _popupTop = 595.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      Positioned(left: 24, top: 32, child: BackChevron(buttonKey: const Key('submit-back'), onTap: onBack)),
      Positioned(left: 322, top: 32, child: LessonHintButton(onTap: onHint)),
      const Positioned(left: 24, top: 80, child: SizedBox(width: 342,
        child: AppText(lessonTitle, variant: AppTextVariant.h2))),
      // Frame: the task text is 343 wide at 25/165 and runs past the viewport.
      const Positioned(left: 25, top: 165, child: SizedBox(width: 343,
        child: AppText(TrialLessonScreen.taskOne, variant: AppTextVariant.body))),
      Positioned(left: _popupLeft, top: _popupTop, child: TutorialPopup(
        text: popupText, onPrev: onPrevHint, onNext: onNextHint)),
      // Frame 485:6999 draws the paperclip at 305/762 — the very control the
      // coach mark above tells the user to press. It was missing from the screen.
      Positioned(left: 305, top: 762,
        child: LessonAttachButton(onTap: onAttach)),
    ]))),
  );
}
