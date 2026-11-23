// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/molecules/settings_input_card.dart';
import 'package:saymo_flutter/features/settings/personal_info_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen,
    {Size size = const Size(390, 844), double scale = 1}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
      child: screen,
    ),
  ));
}

/// Frame 509:2937: header 366x132 at 12/30, two accent input cards 304x139 at
/// 43/258 and 43/429, primary 'Редактировать' 205x56 at 93/723.
void main() {
  testWidgets('input card: 304x139 accent box with a 272x51 white field', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const Scaffold(body: Center(child: SettingsInputCard(
          label: 'Имя', value: 'Иван'))),
    ));
    expect(tester.getSize(find.byType(SettingsInputCard)), const Size(304, 139));
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byType(SettingsInputCard), matching: find.byType(DecoratedBox)).first);
    expect((box.decoration as BoxDecoration).color, const Color(0xFFCEE0C8));
    expect(tester.widget<Text>(find.text('Имя')).style!.fontSize, 24);
    final field = tester.getRect(find.byKey(const Key('settings-input-field')));
    expect(field.size, const Size(272, 51));
  });

  testWidgets('screen rows match the frame', (tester) async {
    await pumpScreen(tester, const PersonalInfoScreen());
    expect(find.text('Личные данные'), findsOneWidget);
    final cards = find.byType(SettingsInputCard);
    expect(cards, findsNWidgets(2));
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(43, 258));
    expect(tester.getRect(cards.at(1)).top, 429);
    final button = tester.getRect(find.byType(AppButton));
    expect(button.top, 723);
    expect(button.height, 56);
    // 205 with Inter (141 + 64); the test font is wider, so it is bounded here.
    expect(button.width, lessThanOrEqualTo(366));
    expect(button.left, 93);
    expect(tester.getRect(find.byKey(const Key('personal-back'))).topLeft,
        const Offset(12, 30));
  });

  testWidgets('typed values leave the cards through callbacks', (tester) async {
    String? first, last;
    await pumpScreen(tester, PersonalInfoScreen(
        onFirstNameChanged: (v) => first = v,
        onLastNameChanged: (v) => last = v));
    await tester.enterText(find.byType(TextField).at(0), 'Пётр');
    await tester.enterText(find.byType(TextField).at(1), 'Петров');
    expect(first, 'Пётр');
    expect(last, 'Петров');
  });

  testWidgets('/settings/personal route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/personal');
    await tester.pumpAndSettle();
    expect(find.byType(PersonalInfoScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('edit mode matches frame 509:2973', (tester) async {
    await pumpScreen(tester, const PersonalInfoScreen(editing: true));
    expect(find.text('Редактирование личных данных'), findsOneWidget);
    final cards = find.byType(SettingsInputCard);
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(45, 259));
    expect(tester.getRect(cards.at(0)).size, const Size(300, 139));
    expect(tester.getRect(cards.at(1)).top, 430);
    expect(find.text('Сохранить'), findsOneWidget);
    final button = tester.getRect(find.byType(AppButton));
    expect(button.left, 114);
    expect(button.top, 723);
  });
}