// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:6999, 390 x 844.
///
/// The lesson page under a 50% `stateLocked` scrim, the coach mark at 6/595 and
/// the paperclip at 305/762 — the control the popup asks the user to press.
class SubmitAnswerScreen extends StatelessWidget {
  const SubmitAnswerScreen({super.key, this.onBack, this.onPrevHint,
      this.onNextHint, this.onHint, this.onAttach, this.runs = trialLessonOne});
  final VoidCallback? onBack, onPrevHint, onNextHint, onHint, onAttach;
  final List<TrialRun> runs;

  static const lessonTitle = 'Занятие №1';
  static const popupText = 'Когда выполните задание, сфотографируйте его, '
      'нажмите на значок скрепки и отправьте фото ответа';

  @override
  Widget build(BuildContext context) => Stack(children: [
    TrialLessonPage(title: lessonTitle, runs: runs, bodyTop: 165,
        onBack: onBack, onHint: onHint, showAttach: false),
    Positioned(left: -8, top: 0, child: IgnorePointer(child: Container(
      key: const Key('submit-scrim'),
      width: 406, height: 844,
      color: FigmaTokens.colorStateLocked.withValues(alpha: 0.5),
    ))),
    Positioned(left: 6, top: 595, child: TutorialPopup(
      text: popupText, onPrev: onPrevHint, onNext: onNextHint)),
    Positioned(left: 305, top: 762,
      child: LessonAttachButton(onTap: onAttach)),
  ]);
}
