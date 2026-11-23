// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/back_chevron.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/typography/app_text.dart';
import 'attach_popup.dart';
import 'lesson_hints.dart';
import 'trial_lesson_content.dart';

export 'trial_lesson_content.dart';

/// Trial lesson page of frames 531:1205 / 531:1295, 390x844.
///
/// Layout from the live file: a 143 px band of `surface`, the title centred at
/// 24/80, the body text at 25/157 (343 wide) with 24/32 headings and 16/24
/// lines, and the paperclip at 305/762. The body scrolls under the fixed band.
/// The paperclip opens [AttachPopup] (frame 264) as an overlay.
class TrialLessonScreen extends StatefulWidget {
  const TrialLessonScreen({super.key, required this.number, required this.runs,
      this.onBack, this.onHint, this.onAttach, this.onUploadDone,
      this.bodyLeft = 25, this.bodyTop = 157});
  final String number;
  final List<TrialRun> runs;
  final VoidCallback? onBack, onHint, onAttach, onUploadDone;
  /// Body text origin: 25/157 in 531:1205, 23/156 in 531:1295.
  final double bodyLeft, bodyTop;

  static const bandHeight = 143.0;
  static const contentTop = 147.0;

  /// The same body as one plain string, for the frames that dim the page.
  static final taskOne = trialLessonOne.map((run) => run.text).join();
  static final taskTwo = trialLessonTwo.map((run) => run.text).join();

  @override
  State<TrialLessonScreen> createState() => _TrialLessonScreenState();
}

class _TrialLessonScreenState extends State<TrialLessonScreen>
    with SingleTickerProviderStateMixin {
  bool _hintOpen = false;
  /// The clip has grown into the "Занятие выполнено" action.
  bool _attached = false;
  late final AnimationController _sheet = AnimationController(
      vsync: this, duration: sheetSlide);
  bool get _sheetOpen => _sheet.value > 0;

  /// Frame 264 is 407x408: as a bottom sheet it rests at 436..844 and slides in
  /// from below the screen.
  static const sheetHeight = AttachPopup.height;
  static const sheetTop = 844.0 - sheetHeight;
  /// 360 ms total: the 220 ms morph runs first, the sheet starts at 30% and
  /// lands at the end.
  static const sheetSlide = Duration(milliseconds: 360);
  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  /// One tap: the clip morphs into the action and the photo sheet rises.
  void _openAttach() {
    if (widget.onAttach != null) {
      widget.onAttach!();
      return;
    }
    setState(() => _attached = true);
    _sheet.forward();
  }

  void _closeAttach() => _sheet.reverse();

  /// Decided at tap time, not at build time: the action is not rebuilt by the
  /// sheet animation, so a captured closure would keep the old branch.
  void _onActionTap() {
    if (_sheetOpen || _sheet.isAnimating) {
      _closeAttach();
      return;
    }
    _openAttach();
  }

  /// The bulb is the walkthrough, not a snackbar: it works on every lesson.
  void _openHint() {
    if (widget.onHint != null) {
      widget.onHint!();
      return;
    }
    setState(() => _hintOpen = true);
  }

  void _closeHint() => setState(() => _hintOpen = false);

  @override
  Widget build(BuildContext context) => Stack(children: [
    TrialLessonPage(
      title: widget.number, runs: widget.runs,
      bodyLeft: widget.bodyLeft, bodyTop: widget.bodyTop,
      onBack: widget.onBack, onHint: _openHint,
      // The screen draws the morphing clip itself, under the sheet.
      showAttach: false,
    ),
    // The action: 67x65 clip at 305/762 or the 246x56 button at 126/767, both
    // anchored to the right edge so it grows leftwards. It sits below the sheet:
    // once the sheet covers the bottom, the sheet's own action is the one on
    // screen, and the pill is back as soon as the sheet is dismissed.
    AnimatedPositioned(
      duration: LessonAttachButton.morph, curve: Curves.easeOutCubic,
      right: 18, bottom: _attached ? 21 : 17,
      child: LessonAttachButton(
        expanded: _attached,
        onTap: _onActionTap,
      ),
    ),
    AnimatedBuilder(animation: _sheet, builder: (context, child) {
      // The morph of the action goes first (0..220 ms), the sheet follows after
      // a short beat, so the button is seen growing before the sheet covers it.
      final t = Curves.easeOutCubic
          .transform(const Interval(0.3, 1).transform(_sheet.value));
      if (t == 0) return const SizedBox.shrink();
      return Stack(children: [
        Positioned.fill(child: GestureDetector(
          key: const Key('attach-scrim'),
          behavior: HitTestBehavior.opaque,
          onTap: _closeAttach,
          child: ColoredBox(color: FigmaTokens.colorBlack900
              .withValues(alpha: 0.25 * t)))),
        Positioned(left: -8, top: sheetTop + sheetHeight * (1 - t), child: child!),
      ]);
    }, child: Container(
      key: const Key('attach-popup'),
      decoration: const BoxDecoration(boxShadow: AppShadows.card),
      child: AttachPopup(
        onClose: _closeAttach,
        onDone: () {
          _closeAttach();
          widget.onUploadDone?.call();
        },
      ),
    )),
    if (_hintOpen) LessonHintOverlay(
        attachExpanded: _attached, onClose: _closeHint),
  ]);
}

/// The shared page: used as is by the lesson and under the scrim by the
/// "submit answer" frame.
class TrialLessonPage extends StatelessWidget {
  const TrialLessonPage({super.key, required this.title, required this.runs,
      this.onBack, this.onHint, this.onAttach, this.showAttach = true,
      this.bodyLeft = 25, this.bodyTop = 157});
  final String title;
  final List<TrialRun> runs;
  final VoidCallback? onBack, onHint, onAttach;
  final double bodyLeft, bodyTop;

  /// False when the caller draws its own paperclip above a scrim.
  final bool showAttach;

  @override
  Widget build(BuildContext context) {
    // The theme styles carry the GoogleFonts registration; the raw
    // AppTypography styles name the family but never trigger its download.
    // Figma sets the body runs to 16/24 with 8 px of paragraph spacing, and
    // every line here is its own paragraph, so a 2.0 line box (32 px) matches
    // the live pitch; Flutter has no paragraph spacing.
    final textTheme = Theme.of(context).textTheme;
    final heading = textTheme.titleLarge ?? AppTypography.headingH3;
    final body = (textTheme.bodyMedium ?? AppTypography.body)
        .copyWith(height: 2);
    return Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundSurfaceRaised,
    body: SizedBox(width: 390, height: 844, child: Stack(children: [
      Positioned.fill(child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(top: bodyTop,
              left: bodyLeft, right: 390 - bodyLeft - 343),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(
              key: const Key('lesson-body'),
              TextSpan(style: body, children: [
                for (final run in runs)
                  TextSpan(text: run.text, style: run.heading ? heading : body),
              ]),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 120),
          ]),
        ),
      )),
      // Frame 276: a 470-wide band that bleeds 40 px on each side.
      Positioned(left: -40, top: 0, child: Container(
        width: 470, height: TrialLessonScreen.bandHeight,
        color: FigmaTokens.colorBackgroundSurface)),
      Positioned(left: 24, top: 80, child: SizedBox(width: 342,
        child: AppText(title, variant: AppTextVariant.h2,
            textAlign: TextAlign.center, boxHeight: 40))),
      Positioned(left: 24, top: 32,
        child: BackChevron(buttonKey: const Key('lesson-back'), onTap: onBack)),
      Positioned(left: 322, top: 32,
        child: LessonHintButton(onTap: onHint)),
      // Frame 531:1210: the paperclip is always drawn, even without a handler.
      if (showAttach) Positioned(left: 305, top: 762,
        child: LessonAttachButton(onTap: onAttach)),
    ])),
  );
  }
}
