// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 509:756, 390 x 844.
class TrialDifficultyScreen extends StatelessWidget {
  const TrialDifficultyScreen({super.key, this.onBack, this.onAnswer});
  final VoidCallback? onBack;
  final ValueChanged<String>? onAnswer;

  static const title = 'Насколько сложным было занятие?';
  static const answers = ['Слишком сложное', 'Подходящий уровень', 'Слишком простое'];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      Positioned(left: 34, top: 32, child: Semantics(
        button: true, label: 'Назад',
        child: GestureDetector(
          key: const Key('trial-difficulty-back'),
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: const AppIcon(AppIconKind.chevronLeft),
        ),
      )),
      const Positioned(left: 35, top: 184, child: SizedBox(width: 320,
        child: AppText(title, variant: AppTextVariant.h2,
            textAlign: TextAlign.center, maxLines: 2, boxHeight: 69))),
      for (var i = 0; i < answers.length; i++)
        Positioned(left: 63, top: 381 + i * 80, child: SizedBox(width: 264,
          child: AppButton(label: answers[i], fullWidth: true,
              onPressed: () => onAnswer?.call(answers[i])))),
    ]))),
  );
}
