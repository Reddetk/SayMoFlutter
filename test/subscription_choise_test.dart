// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/plan_card.dart';
import 'package:saymo_flutter/features/settings/subscription_choise_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 268:3725: three cards at 20/114 and the 180x56 "Подключить" at
/// 205/755.
void main() {
  testWidgets('cards and the action on the frame offsets', (tester) async {
    await pumpScreen(tester, const SubscriptionChoiseScreen());
    final cards = find.byType(PlanCard);
    expect(cards, findsNWidgets(3));
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(20, 114));
    expect(tester.getRect(cards.at(1)).top, 468);
    expect(tester.getRect(cards.at(2)).top, 822);
    final action = tester.getRect(find.byType(TextButton));
    expect(action.topLeft, const Offset(205, 755));
    expect(action.size, const Size(180, 56));
    expect(find.text(SubscriptionChoiseScreen.connectLabel), findsOneWidget);
  });

  testWidgets('the action reports the selected plan', (tester) async {
    String? connected;
    await pumpScreen(tester, SubscriptionChoiseScreen(
        onConnect: (p) => connected = p));
    // Nothing is preselected: the action does nothing until a card is picked.
    await tester.tap(find.text(SubscriptionChoiseScreen.connectLabel));
    expect(connected, isNull);
    await tester.tap(find.byType(PlanCard).at(1));
    await tester.pump();
    await tester.tap(find.text(SubscriptionChoiseScreen.connectLabel));
    expect(connected, 'Движение вперед');
  });

  testWidgets('the home banner opens the chooser, the action pays',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pump(const Duration(milliseconds: 300));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/home');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('выберите тарифный план').last);
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionChoiseScreen), findsOneWidget);
    await tester.tap(find.byType(PlanCard).first);
    await tester.pump();
    await tester.tap(find.text(SubscriptionChoiseScreen.connectLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Платеж обрабатывается'), findsOneWidget);
  });
}
