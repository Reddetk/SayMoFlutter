// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 509:860, 390 x 844.
///
/// The exercises are the exported screenshots (`tutorial_1..4.png`, nodes
/// 531:1349..531:1354), not redrawn shapes.
class TutorialCreativeScreen extends StatelessWidget {
  const TutorialCreativeScreen({super.key, this.onBack, this.onHint, this.onDone});
  final VoidCallback? onBack, onHint, onDone;

  static const lessonTitle = 'Занятие №3';
  static const lessonKind = 'Творческое';
  static const intro = 'Расставьте буквы в соответствии с цифрами. '
      'Какие слова получились?';
  static const task = 'Дорисуйте домики так, чтобы они стали одинаковые.';
  static const doneLabel = 'Занятие выполнено';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      // Header: bare chevron at 24/32, the hint bulb at 322/32.
      Positioned(left: 24, top: 32, child: Semantics(
        button: true, label: 'Назад',
        child: GestureDetector(
          key: const Key('tutorial-back'),
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: const AppIcon(AppIconKind.chevronLeft),
        ),
      )),
      // Hint bulb (531:1358) is not exported yet: the node is not reachable via
      // getNodeByIdAsync in the current Figma session, so the control is absent.
      Positioned(left: 322, top: 32, child: LessonHintButton(onTap: onHint)),
      const Positioned(left: 24, top: 80, child: SizedBox(width: 342,
        child: AppText(lessonTitle, variant: AppTextVariant.h2))),
      const Positioned(left: 98, top: 123, child: SizedBox(width: 195,
        child: AppText(lessonKind, variant: AppTextVariant.body))),
      const Positioned(left: 21, top: 193, child: SizedBox(width: 348,
        child: AppText(intro, variant: AppTextVariant.body, boxHeight: 96))),
      _image('tutorial_1', top: 305, height: 114),
      _image('tutorial_2', top: 431, height: 109),
      _image('tutorial_3', top: 552, height: 108),
      const Positioned(left: 20, top: 685, child: SizedBox(width: 350,
        child: AppText(task, variant: AppTextVariant.body, boxHeight: 64))),
      _image('tutorial_4', top: 765, height: 101),
      // Frame 509:911 adds the completion action at 72/767.
      if (onDone != null) Positioned(left: 72, top: 767, child: SizedBox(
        width: 246, height: 56, child: AppButton(
          label: doneLabel, fullWidth: true, onPressed: onDone))),
    ]))),
  );

  static Widget _image(String name, {required double top, required double height}) =>
      Positioned(left: 20, top: top, child: SizedBox(width: 350, height: height,
        child: Image.asset('assets/icons/$name.png', fit: BoxFit.fill)));
}
