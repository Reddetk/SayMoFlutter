// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/molecules/tutorial_popup.dart';

/// One step of the walkthrough the bulb opens on a lesson.
class LessonHint {
  const LessonHint(this.text);
  final String text;
}

/// The three coach marks of the live file, in their order:
/// 485:6878 -> 485:6999 -> 485:7026. The third one is the frame that tells the
/// user the bulb brings this walkthrough back, so the same three steps are what
/// the bulb shows on any lesson.
const lessonHints = <LessonHint>[
  LessonHint('Просмотрите занятие, выполните задания, записав ответы на бумаге'),
  LessonHint('Когда выполните задание, сфотографируйте его, нажмите на значок '
      'скрепки и отправьте фото ответа'),
  LessonHint('Если захотите снова просмотреть как проходить занятия — нажмите '
      'на значок лампочки'),
];

/// The walkthrough over the current lesson, opened by the bulb.
///
/// Geometry of frame 485:6999: the 50% scrim, the 377x160 popup at 6/595 with
/// its text at 78/32 and the chevrons at 20/58 and 315/58, and the paperclip at
/// 305/762 above the scrim — the control the second step talks about. The first
/// step hides the back arrow (485:6878) and the last forward arrow closes the
/// walkthrough.
class LessonHintOverlay extends StatefulWidget {
  const LessonHintOverlay({super.key, required this.onClose, this.startAt = 0,
      this.attachExpanded = false});
  final VoidCallback onClose;
  final int startAt;
  /// Mirrors the lesson's action: once the clip has grown into "Занятие
  /// выполнено", the walkthrough points at that button instead of the clip.
  final bool attachExpanded;

  @override
  State<LessonHintOverlay> createState() => _LessonHintOverlayState();
}

class _LessonHintOverlayState extends State<LessonHintOverlay> {
  late int _step = widget.startAt.clamp(0, lessonHints.length - 1);

  bool get _first => _step == 0;
  bool get _last => _step == lessonHints.length - 1;

  void _back() => setState(() => _step--);

  void _forward() {
    if (_last) {
      widget.onClose();
      return;
    }
    setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
    // Tapping the dimmed page closes the walkthrough.
    Positioned(left: -8, top: 0, child: GestureDetector(
      key: const Key('hint-scrim'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.onClose,
      child: Container(width: 406, height: 844,
        color: FigmaTokens.colorStateLocked.withValues(alpha: 0.5)),
    )),
    Positioned(left: 6, top: 595, child: TutorialPopup(
      key: const Key('hint-popup'),
      text: lessonHints[_step].text,
      showPrev: !_first,
      onPrev: _back,
      onNext: _forward,
    )),
    // The paperclip the second step points at, above the scrim.
    Positioned(right: 18, bottom: widget.attachExpanded ? 21 : 17,
      child: IgnorePointer(child: LessonAttachButton(
          buttonKey: const Key('hint-attach'),
          expanded: widget.attachExpanded))),
  ]);
}
