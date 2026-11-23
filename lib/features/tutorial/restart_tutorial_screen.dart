// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/tutorial_popup.dart';
import '../../design_system/typography/app_text.dart';
import 'trial_lesson_screen.dart';

/// Final Figma frame 485:7026, 390 x 844.
///
/// The lesson text (lesson 02 breaks) plus the full 377x160 coach mark at 7/154
/// with the restart hint and a grey page overlay behind it.
class RestartTutorialScreen extends StatelessWidget {
  const RestartTutorialScreen({super.key, this.onBack, this.onPrevHint,
      this.onNextHint});
  final VoidCallback? onBack, onPrevHint, onNextHint;

  static const lessonTitle = 'Занятие №1';
  static const popupText = 'Если захотите снова просмотреть как проходить '
      'занятия — нажмите на значок лампочки';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorButtonInverseBgDefault,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      Positioned(left: 25, top: 32, child: Semantics(
        button: true, label: 'Назад',
        child: GestureDetector(
          key: const Key('restart-back'),
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: const AppIcon(AppIconKind.chevronLeft),
        ),
      )),
      const Positioned(left: 25, top: 80, child: SizedBox(width: 342,
        child: AppText(lessonTitle, variant: AppTextVariant.h2))),
      const Positioned(left: 26, top: 165, child: SizedBox(width: 343,
        child: AppText(TrialLessonScreen.taskTwo, variant: AppTextVariant.body))),
      // Frame 485:7036: the grey page overlay that dims the task behind.
      Positioned.fill(child: IgnorePointer(child: ColoredBox(
        color: FigmaTokens.colorBackgroundDisabled.withValues(alpha: 0.5)))),
      Positioned(left: 7, top: 154, child: TutorialPopup(
        text: popupText, onPrev: onPrevHint, onNext: onNextHint)),
    ]))),
  );
}
