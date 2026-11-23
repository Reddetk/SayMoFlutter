// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/assets/app_assets.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/molecules/back_chevron.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/typography/app_text.dart';
import 'lesson_hints.dart';
import 'trial_finished_popup.dart';

/// Final Figma frame 509:860 / 509:911, 390 x 844.
///
/// The exercises are the exported screenshots (`tutorial_1..4.png`, nodes
/// 531:1349..531:1354), not redrawn shapes.
///
/// In Trial / Lesson 03 the action opens `Popup/Buttons` (509:957) over the
/// page: "Отлично! Вы завершили три пробных занятия", the registration action
/// and "Позже". The frame places the popup on its own canvas, so it is centred
/// over a 25% scrim.
class TutorialCreativeScreen extends StatefulWidget {
  const TutorialCreativeScreen({super.key, this.onBack, this.onHint, this.onDone,
      this.onRegister, this.onLater});
  final VoidCallback? onBack, onHint;
  /// Leaves the screen directly, used by the tutorial flow and by previews.
  final VoidCallback? onDone;
  /// Actions of the finished popup; when set, the action opens the popup.
  final VoidCallback? onRegister, onLater;

  static const lessonTitle = 'Занятие №3';
  static const lessonKind = 'Творческое';
  static const intro = 'Расставьте буквы в соответствии с цифрами. '
      'Какие слова получились?';
  static const task = 'Дорисуйте домики так, чтобы они стали одинаковые.';
  static const doneLabel = 'Занятие выполнено';

  @override
  State<TutorialCreativeScreen> createState() => _TutorialCreativeScreenState();
}

class _TutorialCreativeScreenState extends State<TutorialCreativeScreen> {
  bool _finished = false;

  bool get _hasAction => widget.onDone != null || widget.onRegister != null ||
      widget.onLater != null;

  void _onDone() {
    if (widget.onDone != null) {
      widget.onDone!();
      return;
    }
    setState(() => _finished = true);
  }

  bool _hintOpen = false;

  /// The bulb is the walkthrough of how lessons work (485:6878 chain).
  void _openHint() {
    if (widget.onHint != null) {
      widget.onHint!();
      return;
    }
    setState(() => _hintOpen = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: Stack(children: [
      SingleChildScrollView(child: SizedBox(width: 390, height: 866,
        child: Stack(children: [
        // Frame 277: a 470-wide, 173-tall band that bleeds 40 px each side.
        Positioned(left: -40, top: 0, child: Container(
          width: 470, height: 173,
          color: FigmaTokens.colorBackgroundSurface)),
        // Header: bare chevron at 24/32, the hint bulb at 322/32.
        Positioned(left: 24, top: 32, child: BackChevron(buttonKey: const Key('tutorial-back'), onTap: widget.onBack)),
        Positioned(left: 322, top: 32, child: LessonHintButton(onTap: _openHint)),
        const Positioned(left: 24, top: 80, child: SizedBox(width: 342,
          child: AppText(TutorialCreativeScreen.lessonTitle, variant: AppTextVariant.h2,
              textAlign: TextAlign.center))),
        const Positioned(left: 24, top: 123, child: SizedBox(width: 342,
          child: AppText(TutorialCreativeScreen.lessonKind, variant: AppTextVariant.body,
              textAlign: TextAlign.center))),
        const Positioned(left: 21, top: 193, child: SizedBox(width: 348,
          child: AppText(TutorialCreativeScreen.intro, variant: AppTextVariant.h3, boxHeight: 96))),
        _image(AppAssets.tutorial1, top: 305, height: 114),
        _image(AppAssets.tutorial2, top: 431, height: 109),
        _image(AppAssets.tutorial3, top: 552, height: 108),
        const Positioned(left: 20, top: 685, child: SizedBox(width: 350,
          child: AppText(TutorialCreativeScreen.task, variant: AppTextVariant.h3, boxHeight: 64))),
        _image(AppAssets.tutorial4, top: 765, height: 101),
        // Rectangle 162: the white fade that softens the page bottom (803).
        Positioned(left: -1, top: 803, child: IgnorePointer(child: Container(
          width: 391, height: 46,
          decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [FigmaTokens.colorWhite0.withValues(alpha: 0),
                FigmaTokens.colorWhite0])))),
        ),
        // Frame 509:911 adds the completion action at 72/767.
        if (_hasAction) Positioned(left: 72, top: 767, child: SizedBox(
          width: 246, height: 56, child: AppButton(
            label: TutorialCreativeScreen.doneLabel, fullWidth: true,
            onPressed: _onDone))),
      ]))),
      if (_finished) ..._finishedOverlay(),
      if (_hintOpen) LessonHintOverlay(
          onClose: () => setState(() => _hintOpen = false)),
    ]),
  );

  List<Widget> _finishedOverlay() => [
    Positioned.fill(child: IgnorePointer(child: Container(
      key: const Key('finished-scrim'),
      color: FigmaTokens.colorBlack900.withValues(alpha: 0.25)))),
    Center(child: TrialFinishedPopup(
      onRegister: widget.onRegister,
      onLater: () => widget.onLater?.call(),
    )),
  ];

  static Widget _image(String asset, {required double top, required double height}) =>
      Positioned(left: 20, top: top, child: SizedBox(width: 350, height: height,
        child: Image.asset(asset, fit: BoxFit.fill)));
}
