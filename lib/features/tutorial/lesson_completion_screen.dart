// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import 'lesson_hints.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:6878, 390 x 844.
///
/// The lesson page under the same 50% scrim as the other coach marks, the
/// 319x136 popup at 36/354 with a single right arrow (the frame hides the left
/// one) and the paperclip at 305/762 above the scrim.
class LessonCompletionScreen extends StatefulWidget {
  const LessonCompletionScreen({super.key, this.onBack, this.onHint,
      this.onNextHint, this.onAttach});
  final VoidCallback? onBack, onHint, onNextHint, onAttach;

  static const lessonTitle = 'Занятие №1';
  static const popupText =
      'Просмотрите занятие, выполните задания, записав ответы на бумаге';

  @override
  State<LessonCompletionScreen> createState() =>
      _LessonCompletionScreenState();
}

class _LessonCompletionScreenState extends State<LessonCompletionScreen> {
  bool _hintOpen = false;

  void _openHint() {
    if (widget.onHint != null) {
      widget.onHint!();
      return;
    }
    setState(() => _hintOpen = true);
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
    TrialLessonPage(title: LessonCompletionScreen.lessonTitle,
        runs: trialLessonOne, bodyTop: 165, onBack: widget.onBack,
        onHint: _openHint, showAttach: false),
    if (!_hintOpen) ...[
      Positioned(left: -8, top: 0, child: IgnorePointer(child: Container(
        key: const Key('completion-scrim'),
        width: 406, height: 844,
        color: FigmaTokens.colorStateLocked.withValues(alpha: 0.5),
      ))),
      Positioned(left: 36, top: 354, child: TutorialPopup(
        text: LessonCompletionScreen.popupText, width: 319, height: 136,
        textLeft: 20, textTop: 32, textWidth: 221,
        nextLeft: 257, buttonTop: 58, nextTop: 46,
        showPrev: false, onNext: widget.onNextHint)),
      Positioned(left: 305, top: 762,
        child: LessonAttachButton(onTap: widget.onAttach)),
    ],
    if (_hintOpen) LessonHintOverlay(
        onClose: () => setState(() => _hintOpen = false)),
  ]);
}
