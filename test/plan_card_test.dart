// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/molecules/plan_card.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
import 'package:saymo_flutter/features/settings/subscription_plans.dart';

Future<void> pumpCard(WidgetTester tester, Widget card) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: card)),
  ));
}

/// Card/Subscription of 268:3994: 350x330, title centred at 22, four icon rows
/// on a 60 px pitch from 83, the 134x93 price block at 201/83.
void main() {
  testWidgets('frame geometry of a plan card', (tester) async {
    await pumpCard(tester, PlanCard(
      title: planStepByStep.title,
      price: planStepByStep.price,
      priceRub: planStepByStep.priceRub,
      features: planStepByStep.features,
    ));
    expect(tester.getSize(find.byType(PlanCard)), const Size(350, 330));
    final title = tester.getRect(find.ancestor(
        of: find.text('Шаг за шагом'), matching: find.byType(AppText)));
    expect(title.topLeft, const Offset(0, 22));
    expect(title.width, 350);
    expect(tester.getRect(find.text('30 дней')).top, 93);
    expect(tester.getRect(find.text('12  занятий')).top, 153);
    expect(tester.getRect(find.text('4 творческих занятия')).top, 211);
    final block = tester.getRect(find.byKey(const Key('plan-price-block')));
    expect(block.topLeft, const Offset(201, 83));
    expect(block.size, const Size(134, 93));
    expect(find.text('27 BYN'), findsOneWidget);
    expect(find.text('750 ₽'), findsOneWidget);
    // Exported text widths: the long features wrap, the short ones do not.
    expect(tester.getSize(find.text('30 дней')).width, lessThanOrEqualTo(63));
    expect(tester.getRect(find.text('4 творческих занятия')).height,
        greaterThan(30));
  });

  testWidgets('border is 1 px black, 2 px brand green when selected',
      (tester) async {
    await pumpCard(tester, const PlanCard(
        title: 'Шаг за шагом', features: [], price: '27 BYN', priceRub: '750 ₽'));
    BoxDecoration decoration() => tester
        .widget<DecoratedBox>(find.descendant(of: find.byType(PlanCard),
            matching: find.byType(DecoratedBox)).first)
        .decoration as BoxDecoration;
    expect(decoration().border!.top.width, 1);
    expect(decoration().border!.top.color, FigmaTokens.colorTextPrimary);

    await pumpCard(tester, const PlanCard(title: 'Шаг за шагом', features: [],
        price: '27 BYN', priceRub: '750 ₽', selected: true));
    expect(decoration().border!.top.width, 2);
    expect(decoration().border!.top.color, FigmaTokens.colorButtonBgDefault);
    expect(decoration().color, FigmaTokens.colorButtonInverseBgDefault);
  });

  testWidgets('trial card: locked fill and the outlined badge', (tester) async {
    await pumpCard(tester, PlanCard(
        title: planTrial.title, trial: true, features: planTrial.features));
    expect(find.byKey(const Key('plan-price-block')), findsNothing);
    final badge = tester.getRect(find.byKey(const Key('plan-trial-badge')));
    expect(badge.topLeft, const Offset(200, 83));
    expect(badge.size, const Size(141, 93));
    expect(find.text(PlanCard.trialBadge), findsOneWidget);
    expect(find.text('3  занятия'), findsOneWidget);
  });

  testWidgets('the dimmed row is at 50% opacity', (tester) async {
    await pumpCard(tester, PlanCard(
        title: planStepByStep.title, features: planStepByStep.features,
        price: planStepByStep.price, priceRub: planStepByStep.priceRub));
    final gift = find.ancestor(of: find.text('Обмен баллов на подарки'),
        matching: find.byType(Opacity));
    expect(tester.widget<Opacity>(gift.first).opacity, 0.5);
  });
}
