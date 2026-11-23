// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/payment_row.dart';
import 'package:saymo_flutter/features/settings/payment_history_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 604:1849: five 366-wide payment rows starting at 12/202, 8 apart.
void main() {
  testWidgets('row lays its four texts at the frame offsets', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const Scaffold(body: Align(alignment: Alignment.topLeft,
        child: PaymentRow(date: '01/05/2026', plan: 'Шаг за шагом',
            price: '27 BYN', status: 'В обработке'))),
    ));
    final row = tester.getRect(find.byType(PaymentRow));
    expect(row.size, const Size(366, 148));
    Offset at(String text) => tester.getRect(find.text(text)).topLeft;
    expect(at('01/05/2026'), const Offset(16, 12));
    expect(at('Шаг за шагом'), const Offset(16, 52));
    expect(at('27 BYN'), const Offset(241, 48));
    expect(at('В обработке'), const Offset(180, 96));
  });

  testWidgets('screen uses the exported status x per row', (tester) async {
    await pumpScreen(tester, const PaymentHistoryScreen());
    final statuses = find.text('Подтвержден');
    // The card starts at x=12, so the exported offsets land at +12.
    expect(tester.getRect(statuses.at(0)).left, 188);
    expect(tester.getRect(statuses.at(1)).left, 188);
    expect(tester.getRect(find.text('Отклонен')).left, 243);
  });

  testWidgets('screen: header, five rows and the exported texts', (tester) async {
    await pumpScreen(tester, const PaymentHistoryScreen());
    expect(find.text('История платежей'), findsOneWidget);
    expect(find.byType(PaymentRow), findsNWidgets(5));
    expect(tester.getRect(find.byType(PaymentRow).first).topLeft,
        const Offset(12, 202));
    expect(tester.getRect(find.byType(PaymentRow).at(1)).top, 358);
    expect(tester.getRect(find.byKey(const Key('payments-back'))).topLeft,
        const Offset(12, 30));
    expect(find.text('В обработке'), findsOneWidget);
    expect(find.text('Отклонен'), findsOneWidget);
    expect(find.text('Подтвержден'), findsNWidgets(3));
    // The title is centred in the 366 column (frame 604:1849).
    final title = tester.getRect(find.text('История платежей'));
    expect((title.left + title.right) / 2, 195);
  });

  testWidgets('the sticky help panel sits at 0/684', (tester) async {
    var help = 0;
    await pumpScreen(tester, PaymentHistoryScreen(onHelp: () => help++));
    final panel = tester.getRect(find.byKey(const Key('payments-help-panel')));
    expect(panel.topLeft, const Offset(0, 684));
    expect(panel.size, const Size(390, 160));
    expect(find.text(PaymentHistoryScreen.helpNote), findsOneWidget);
    expect(tester.getRect(find.text(PaymentHistoryScreen.helpNote)).topLeft,
        const Offset(58, 696));
    await tester.tap(find.text('Помощь'));
    expect(help, 1);
  });

  testWidgets('/settings/subscription/payments route opens the screen', (tester) async {
    await pumpScreen(tester, const PaymentHistoryScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/subscription/payments');
    await tester.pumpAndSettle();
    expect(find.byType(PaymentHistoryScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
