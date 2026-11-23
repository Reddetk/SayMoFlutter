// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:7026, 390 x 844.
///
/// The lesson-01 page (body at 26/165) under the 50% scrim, the full 377x160
/// coach mark at 7/154 and the paperclip at 305/762 above it.
class RestartTutorialScreen extends StatelessWidget {
  const RestartTutorialScreen({super.key, this.onBack, this.onHint,
      this.onPrevHint, this.onNextHint, this.onAttach});
  final VoidCallback? onBack, onHint, onPrevHint, onNextHint, onAttach;

  static const lessonTitle = 'Занятие №1';
  static const popupText = 'Если захотите снова просмотреть как проходить '
      'занятия — нажмите на значок лампочки';

  @override
  Widget build(BuildContext context) => Stack(children: [
    TrialLessonPage(title: lessonTitle, runs: trialLessonOne,
        bodyLeft: 26, bodyTop: 165,
        onBack: onBack, onHint: onHint, showAttach: false),
    Positioned(left: -8, top: 0, child: IgnorePointer(child: Container(
      key: const Key('restart-scrim'),
      width: 406, height: 844,
      color: FigmaTokens.colorStateLocked.withValues(alpha: 0.5),
    ))),
    Positioned(left: 7, top: 154, child: TutorialPopup(
      text: popupText, onPrev: onPrevHint, onNext: onNextHint)),
    Positioned(left: 305, top: 762,
      child: LessonAttachButton(onTap: onAttach)),
  ]);
}
