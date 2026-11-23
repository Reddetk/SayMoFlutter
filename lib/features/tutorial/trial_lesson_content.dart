// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
/// Rich text of the trial lessons, read from the live file.
///
/// Each lesson body is one Figma text node with two styles: section headings
/// (Inter Bold 24/32) and body lines (Inter Regular 16/24). The line breaks and
/// the fill-in underscores are part of the text, exactly as exported.
class TrialRun {
  const TrialRun(this.text, {this.heading = false});
  final String text;
  final bool heading;
}

const trialLessonOne = <TrialRun>[
  TrialRun('Произнесите вслух и напишите на листе бумаги:\n', heading: true),
  TrialRun('\nСегодняшнее число, месяц и год:\n______________________________\nДень недели: __________________\nВремя: _______________________\n\n', heading: false),
  TrialRun('Продолжите цифровые ряды. Запишите ответы на бумаге:\n', heading: true),
  TrialRun('\n1, 3, 5,\n2, 4, 6,…\n10, 20, 30,…\n', heading: false),
  TrialRun('\nРаскрасьте одинаковые предметы в один цвет.\n\n', heading: true),
  TrialRun('◯ ✩ □ △ ⬠ ⬡\n△ ⬠ ◯ □ ✩ ⬡\n⬡ □ ⬠ △ ✩ ◯\n', heading: false),
  TrialRun('\nВ каждое слово вставьте указанную букву.\n\nО И У\n\n', heading: true),
  TrialRun('Д… М\nЛ… С\nЛ… К\nК…. Т\nП… К\nД… Ш\nС… Н\nМ… Г\nШ… М\n', heading: false),
  TrialRun('\nВыберите правильный ответ на вопрос:\n\n', heading: true),
  TrialRun('Кто ухаживает за садом?\nучитель садовник\n\nЧто обрезают у деревьев?\nкорни ветки\n\nЧем копают землю вокруг дерева?\nлопатой косой\n\nЧем поливают деревья?\nкраской водой\n\nЧто растёт в саду?\nовощи фрукты\n\nЧто варят из фруктов?\nсуп варенье\n', heading: false),
];

const trialLessonTwo = <TrialRun>[
  TrialRun('Произнесите вслух и напишите на листе бумаги:\n', heading: true),
  TrialRun('\nСегодняшнее число, месяц и год:\n______________________________\nДень недели: __________________\nВремя: _______________________\n\n', heading: false),
  TrialRun('Продолжите цифровые ряды. Запишите ответы на бумаге:\n', heading: true),
  TrialRun('\n1, 3, 5,\n2, 4, 6,…\n10, 20, 30,…\n', heading: false),
  TrialRun('\nРаскрасьте одинаковые предметы в один цвет.\n\n', heading: true),
  TrialRun('◯ ✩ □ △ ⬠ ⬡\n△ ⬠ ◯ □ ✩ ⬡\n⬡ □ ⬠ △ ✩ ◯\n', heading: false),
  TrialRun('\nВ каждое слово вставьте указанную букву.\n\nО И У\n\n', heading: true),
  TrialRun('Д… М\nЛ… С\nЛ… К\nК…. Т\nП… К\nД… Ш\nС… Н\nМ… Г\nШ… М\n', heading: false),
  TrialRun('\nВыберите правильный ответ на вопрос:\n\n', heading: true),
  TrialRun('Кто ухаживает за садом?\nучитель садовник\n\nЧто обрезают у деревьев?\nкорни ветки\n\nЧем копают землю вокруг дерева?\nлопатой косой\n\nЧем поливают деревья?\nкраской водой\n\nЧто растёт в саду?\nовощи фрукты\n\nЧто варят из фруктов?\nсуп варенье\n', heading: false),
];
