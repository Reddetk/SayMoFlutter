// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/lesson_controls.dart';
import '../../design_system/typography/app_text.dart';

/// Frames 531:1205 (Lesson 01) and 531:1295 (Lesson 02): the same layout with a
/// different task text. Back at 24/32, the number at 24/80, the task text in a
/// 343-wide block at 25/157 (23/156 for lesson 02).
///
/// The hint bulb (531:1214) and the attach button (531:1210) are absent: their
/// nodes do not resolve in the live file, so no icon could be exported.
class TrialLessonScreen extends StatelessWidget {
  const TrialLessonScreen({super.key, required this.number, required this.body,
      this.bodyLeft = 25, this.bodyTop = 157, this.onBack, this.onHint,
      this.onAttach});
  final String number, body;
  final double bodyLeft, bodyTop;
  final VoidCallback? onBack, onHint, onAttach;

  static const taskOne = 'Произнесите вслух и напишите на листе бумаги:\n'
      'Сегодняшнее число, месяц и год: ______________________________\n'
      'День недели: __________________\n'
      'Время: _______________________\n'
      'Продолжите цифровые ряды. Запишите ответы на бумаге:\n'
      '1, 3, 5, 2, 4, 6,… 10, 20, 30,…\n'
      'Раскрасьте одинаковые предметы в один цвет.\n'
      '◯ ✩ □ △ ⬠ ⬡ △ ⬠ ◯ □ ✩ ⬡ ⬡ □ ⬠ △ ✩ ◯\n'
      'В каждое слово вставьте указанную букву.\n'
      'О И У\nД… М Л… С Л… К К…. Т П… К Д… Ш С… Н М… Г Ш… М\n'
      'Выберите правильный ответ на вопрос:\n'
      'Кто ухаживает за садом? учитель садовник\n'
      'Что обрезают у деревьев? корни ветки\n'
      'Чем копают землю вокруг дерева? лопатой косой\n'
      'Чем поливают деревья? краской водой\n'
      'Что растёт в саду? овощи фрукты\n'
      'Что варят из фруктов? суп варенье';

  /// Lesson 02 exports one item per line, so the block is taller than lesson 01.
  static const taskTwo = 'Произнесите вслух и напишите на листе бумаги:\n'
      '\n'
      'Сегодняшнее число, месяц и год:\n'
      '______________________________\n'
      'День недели: __________________\n'
      'Время: _______________________\n'
      '\n'
      'Продолжите цифровые ряды. Запишите ответы на бумаге:\n'
      '\n'
      '1, 3, 5,\n'
      '2, 4, 6,…\n'
      '10, 20, 30,…\n'
      '\n'
      'Раскрасьте одинаковые предметы в один цвет.\n'
      '\n'
      '◯ ✩ □ △ ⬠ ⬡\n'
      '△ ⬠ ◯ □ ✩ ⬡\n'
      '⬡ □ ⬠ △ ✩ ◯\n'
      '\n'
      'В каждое слово вставьте указанную букву.\n'
      '\n'
      'О И У\n'
      '\n'
      'Д… М\n'
      'Л… С\n'
      'Л… К\n'
      'К…. Т\n'
      'П… К\n'
      'Д… Ш\n'
      'С… Н\n'
      'М… Г\n'
      'Ш… М\n'
      '\n'
      'Выберите правильный ответ на вопрос:\n'
      '\n'
      'Кто ухаживает за садом?\n'
      'учитель садовник\n'
      '\n'
      'Что обрезают у деревьев?\n'
      'корни ветки\n'
      '\n'
      'Чем копают землю вокруг дерева?\n'
      'лопатой косой\n'
      '\n'
      'Чем поливают деревья?\n'
      'краской водой\n'
      '\n'
      'Что растёт в саду?\n'
      'овощи фрукты\n'
      '\n'
      'Что варят из фруктов?\n'
      'суп варенье';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      LessonBackButton(buttonKey: const Key('lesson-back'), onTap: onBack),
      Positioned(left: 24, top: 80, child: SizedBox(width: 342,
        child: AppText(number, variant: AppTextVariant.h2))),
      Positioned(left: bodyLeft, top: bodyTop, child: SizedBox(width: 343,
        child: AppText(body, variant: AppTextVariant.body))),
      // The frame draws both controls over the task text, so they sit on top.
      Positioned(left: 322, top: 32, child: LessonHintButton(onTap: onHint)),
      Positioned(left: 305, top: 762, child: LessonAttachButton(onTap: onAttach)),
    ]))),
  );
}
