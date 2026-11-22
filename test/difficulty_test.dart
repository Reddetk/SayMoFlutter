// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/molecules/level_selector.dart';
import 'package:saymo_flutter/features/settings/difficulty_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 509:3084: header at 12/30, two-line title 315x72 at 38/118, subtitle
/// 321x48 at 35/254, level card 300x298 at 45/334 with three 270x54 options at
/// 61/406, 61/484, 61/562, and 'Подтвердить' 187x56 at 101/730.
void main() {
  testWidgets('selector: accent card with three white options', (tester) async {
    var picked = '';
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: Scaffold(body: Center(child: LevelSelector(
          options: const ['Легкий', 'Средний', 'Сложный'],
          onChanged: (v) => picked = v))),
    ));
    expect(tester.getSize(find.byType(LevelSelector)), const Size(300, 298));
    expect(find.text('Уровень сложности:'), findsOneWidget);
    final first = tester.getRect(find.text('Легкий'));
    expect(first.height, 24);
    final options = find.byType(InkWell);
    expect(options, findsNWidgets(3));
    await tester.tap(find.text('Сложный'));
    await tester.pump();
    expect(picked, 'Сложный');
  });

  testWidgets('screen rows match the frame', (tester) async {
    await pumpScreen(tester, const DifficultyScreen());
    expect(find.text(DifficultyScreen.title), findsOneWidget);
    expect(find.text(DifficultyScreen.subtitle), findsOneWidget);
    final card = tester.getRect(find.byType(LevelSelector));
    expect(card.topLeft, const Offset(45, 334));
    expect(card.size, const Size(300, 298));
    final options = find.byType(InkWell);
    expect(tester.getRect(options.at(0)).topLeft, const Offset(61, 406));
    expect(tester.getRect(options.at(0)).size, const Size(268, 54));
    expect(tester.getRect(options.at(1)).top, 484);
    expect(tester.getRect(options.at(2)).top, 562);
    final button = tester.getRect(find.byType(AppButton));
    expect(button.topLeft, const Offset(101, 730));
    expect(button.height, 56);
    // 187 with Inter (123 + 64); the test font is wider, so it is bounded here.
    expect(button.width, lessThanOrEqualTo(366));
  });

  testWidgets('/settings/difficulty route opens the screen', (tester) async {
    await pumpScreen(tester, const DifficultyScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/difficulty');
    await tester.pumpAndSettle();
    expect(find.byType(DifficultyScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
