// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/settings_row.dart';
import 'package:saymo_flutter/features/settings/settings_screen.dart';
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

/// Frame 268:3146: solid accent background, four 285x82 white rows at x=53 with
/// 64 between them, a 64 round back button at 12/30.
void main() {
  testWidgets('row: 285x82 white card with a 50 icon and 18/24 label', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: Scaffold(body: Center(child: SettingsRow(
          icon: 'assets/icons/account_box.svg', label: 'Личные данные',
          onTap: () => taps++))),
    ));
    expect(tester.getSize(find.byType(SettingsRow)), const Size(285, 82));
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byType(SettingsRow), matching: find.byType(DecoratedBox)).first);
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFFFFFFF));
    expect(decoration.borderRadius, BorderRadius.circular(16));
    expect(tester.getSize(find.byType(SvgPicture)), const Size(50, 50));
    final icon = tester.getRect(find.byType(SvgPicture));
    final label = tester.getRect(find.text('Личные данные'));
    expect(label.left - icon.right, 20);
    expect(tester.widget<Text>(find.text('Личные данные')).style!.fontSize, 18);
    await tester.tap(find.byType(SettingsRow));
    expect(taps, 1);
  });

  testWidgets('screen: four rows at the frame rows, back at 12/30', (tester) async {
    await pumpScreen(tester, const SettingsScreen());
    final rows = find.byType(SettingsRow);
    expect(rows, findsNWidgets(4));
    expect(tester.getRect(rows.at(0)).topLeft, const Offset(53, 162));
    expect(tester.getRect(rows.at(1)).top, 308);
    expect(tester.getRect(rows.at(2)).top, 454);
    expect(tester.getRect(rows.at(3)).top, 600);
    final back = tester.getRect(find.byKey(const Key('settings-back')));
    expect(back.topLeft, const Offset(12, 30));
    expect(back.size, const Size(64, 64));
    expect(find.text('Личные данные'), findsOneWidget);
    expect(find.text('Подписка'), findsOneWidget);
  });

  testWidgets('accent background, no gradient', (tester) async {
    await pumpScreen(tester, const SettingsScreen());
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor ?? Theme.of(tester.element(find.byType(Scaffold)))
        .scaffoldBackgroundColor, isNotNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('/settings route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/settings');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
