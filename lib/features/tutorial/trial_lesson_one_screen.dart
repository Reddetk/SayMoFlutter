// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 531:1205, 390 x 844.
///
/// The hint bulb (531:1214) and the attach button (531:1210) are absent: their
/// main components are not reachable by id in the live file, so no icon could
/// be exported. The gap is recorded in the plan instead of being redrawn.
class TrialLessonOneScreen extends StatelessWidget {
  const TrialLessonOneScreen({super.key, this.onBack});
  final VoidCallback? onBack;

  static const lessonTitle = 'Занятие №1';

  /// Exported characters, line breaks preserved.
  static const body = 'Произнесите вслух и напишите на листе бумаги:\n'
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

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: SingleChildScrollView(child: SizedBox(width: 390, height: 844,
      child: Stack(children: [
      Positioned(left: 24, top: 32, child: Semantics(
        button: true, label: 'Назад',
        child: GestureDetector(
          key: const Key('lesson-01-back'),
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: const AppIcon(AppIconKind.chevronLeft),
        ),
      )),
      const Positioned(left: 24, top: 80, child: SizedBox(width: 342,
        child: AppText(lessonTitle, variant: AppTextVariant.h2))),
      const Positioned(left: 25, top: 157, child: SizedBox(width: 343,
        child: AppText(body, variant: AppTextVariant.body))),
    ]))),
  );
}
