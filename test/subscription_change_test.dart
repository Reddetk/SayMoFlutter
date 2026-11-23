// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/plan_card.dart';
import 'package:saymo_flutter/features/settings/subscription_change_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 604:1740: three 350x330 cards at 20/114, 20/468 and 20/822.
void main() {
  testWidgets('card places title, prices and features at the frame offsets',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: PlanCard(
            title: 'Шаг за шагом',
            price: '27 BYN',
            priceRub: '750 ₽',
            features: const ['30 дней', '12  занятий'],
            featureWidths: const [63, 185, 112, 120],
          ),
        ),
      ),
    ));
    final card = tester.getRect(find.byType(PlanCard));
    expect(card.size, const Size(350, 330));
    expect(tester.getRect(find.text('Шаг за шагом')).topLeft, const Offset(64, 22));
    expect(tester.getRect(find.text('27 BYN')).topLeft, const Offset(226, 97));
    expect(tester.getRect(find.text('750 ₽')).topLeft, const Offset(246, 137));
    expect(tester.getRect(find.text('30 дней')).topLeft, const Offset(96, 93));
    // Exported per-feature widths (frame 604:1740): 63, 185, 112, 120.
    expect(tester.getSize(find.text('30 дней')).width, lessThanOrEqualTo(63));
  });

  testWidgets('screen: three cards on the frame rows', (tester) async {
    await pumpScreen(tester, const SubscriptionChangeScreen());
    final cards = find.byType(PlanCard);
    expect(cards, findsNWidgets(3));
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(20, 114));
    expect(tester.getRect(cards.at(0)).size, const Size(350, 330));
    expect(tester.getRect(cards.at(1)).top, 468);
    expect(tester.getRect(cards.at(2)).top, 822);
    expect(find.text('Движение вперед'), findsOneWidget);
    expect(find.text('53 BYN'), findsOneWidget);
  });

  testWidgets('tapping a card reports the plan', (tester) async {
    String? picked;
    await pumpScreen(tester, SubscriptionChangeScreen(
        onPlanSelected: (p) => picked = p));
    await tester.tap(find.byType(PlanCard).at(1));
    expect(picked, 'Движение вперед');
  });

  testWidgets('/settings/subscription/change route opens the screen', (tester) async {
    await pumpScreen(tester, const SubscriptionChangeScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/subscription/change');
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionChangeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
