// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import 'lesson_hints.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:7026, 390 x 844.
///
/// The lesson-01 page (body at 26/165) under the 50% scrim, the full 377x160
/// coach mark at 7/154 and the paperclip at 305/762 above it.
class RestartTutorialScreen extends StatefulWidget {
  const RestartTutorialScreen({super.key, this.onBack, this.onHint,
      this.onPrevHint, this.onNextHint, this.onAttach});
  final VoidCallback? onBack, onHint, onPrevHint, onNextHint, onAttach;

  static const lessonTitle = 'Занятие №1';
  static const popupText = 'Если захотите снова просмотреть как проходить '
      'занятия — нажмите на значок лампочки';

  @override
  State<RestartTutorialScreen> createState() => _RestartTutorialScreenState();
}

class _RestartTutorialScreenState extends State<RestartTutorialScreen> {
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
    TrialLessonPage(title: RestartTutorialScreen.lessonTitle,
        runs: trialLessonOne, bodyLeft: 26, bodyTop: 165,
        onBack: widget.onBack, onHint: _openHint, showAttach: false),
    if (!_hintOpen) ...[
      Positioned(left: -8, top: 0, child: IgnorePointer(child: Container(
        key: const Key('restart-scrim'),
        width: 406, height: 844,
        color: FigmaTokens.colorStateLocked.withValues(alpha: 0.5),
      ))),
      Positioned(left: 7, top: 154, child: TutorialPopup(
        text: RestartTutorialScreen.popupText,
        onPrev: widget.onPrevHint, onNext: widget.onNextHint)),
      Positioned(left: 305, top: 762,
        child: LessonAttachButton(onTap: widget.onAttach)),
    ],
    if (_hintOpen) LessonHintOverlay(
        onClose: () => setState(() => _hintOpen = false)),
  ]);
}
