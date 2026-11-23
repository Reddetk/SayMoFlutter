// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/features/settings/subscription_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 519:3161: cards 366x141 at 12/234 and 366x158 at 12/395, three 270x54
/// options at 60/585, 60/663, 60/741.
void main() {
  testWidgets('rows and texts match the frame', (tester) async {
    await pumpScreen(tester, const SubscriptionScreen());
    expect(find.text('Подписка'), findsOneWidget);
    expect(tester.widget<Text>(find.text('Подписка')).textAlign, TextAlign.center);
    expect(find.text('Текущий тариф'), findsOneWidget);
    expect(find.text('Дата следующего \nсписания'), findsOneWidget);
    expect(find.text('01.05.2026'), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('subscription-back'))).topLeft,
        const Offset(12, 30));
    expect(tester.getRect(find.text('Текущий тариф')).top, 261);
    expect(tester.getRect(find.text('Дата следующего \nсписания')).top, 421);
    // Node 519:3203 has an empty fills list: the frame draws no bar there, so
    // nothing must be painted over the date.
    expect(find.byKey(const Key('payment-bar')), findsNothing);
    expect(find.text('Сменить тариф'), findsOneWidget);
    expect(find.text('История платежей'), findsOneWidget);
    expect(find.text('Отменить подписку'), findsOneWidget);
  });

  testWidgets('options sit on the frame rows', (tester) async {
    await pumpScreen(tester, const SubscriptionScreen());
    final options = find.byType(InkWell);
    expect(options, findsNWidgets(3));
    expect(tester.getRect(options.at(0)).topLeft, const Offset(60, 585));
    expect(tester.getRect(options.at(0)).size, const Size(270, 54));
    expect(tester.getRect(options.at(1)).top, 663);
    expect(tester.getRect(options.at(2)).top, 741);
  });

  testWidgets('/settings/subscription route opens the screen', (tester) async {
    await pumpScreen(tester, const SubscriptionScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/subscription');
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('price sits on the exported green pill, date is body size', (tester) async {
    await pumpScreen(tester, const SubscriptionScreen());
    final pill = tester.widget<Container>(find.byKey(const Key('price-pill')));
    expect((pill.decoration! as BoxDecoration).color, const Color(0xFFCEE0C8));
    expect(tester.getSize(find.byKey(const Key('price-pill'))), const Size(167, 40));
    expect(tester.getRect(find.byKey(const Key('price-pill'))).topLeft,
        const Offset(181, 303));
    expect(tester.widget<Text>(find.text('27 BYN')).style!.fontSize, 18);
    expect(tester.widget<Text>(find.text('750 ₽')).style!.fontSize, 16);
    expect(tester.widget<Text>(find.text('01.05.2026')).style!.fontSize, 16);
  });
}