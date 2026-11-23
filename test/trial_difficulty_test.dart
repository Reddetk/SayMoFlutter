// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/features/tutorial/trial_difficulty_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 509:756: back at 34/32, a two-line title in a 69 box at 35/184 and
/// three 264x56 answers at 63/381, 461, 541.
void main() {
  testWidgets('rows and texts match the frame', (tester) async {
    await pumpScreen(tester, const TrialDifficultyScreen());
    expect(find.text(TrialDifficultyScreen.title), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('trial-difficulty-back'))).topLeft,
        const Offset(34, 32));
    expect(tester.getRect(find.text(TrialDifficultyScreen.title)).top, 184);
    final buttons = find.byType(AppButton);
    expect(buttons, findsNWidgets(3));
    expect(tester.getRect(buttons.at(0)).topLeft, const Offset(63, 381));
    expect(tester.getRect(buttons.at(0)).size, const Size(264, 56));
    expect(tester.getRect(buttons.at(1)).top, 461);
    expect(tester.getRect(buttons.at(2)).top, 541);
    expect(find.text('Подходящий уровень'), findsOneWidget);
  });

  testWidgets('each answer reports itself', (tester) async {
    final picked = <String>[];
    await pumpScreen(tester, TrialDifficultyScreen(onAnswer: picked.add));
    await tester.tap(find.text('Слишком сложное'));
    await tester.tap(find.text('Слишком простое'));
    expect(picked, ['Слишком сложное', 'Слишком простое']);
  });

  testWidgets('/trial/difficulty route opens the screen', (tester) async {
    await pumpScreen(tester, const TrialDifficultyScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/trial/difficulty');
    await tester.pumpAndSettle();
    expect(find.byType(TrialDifficultyScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
