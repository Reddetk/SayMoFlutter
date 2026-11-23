// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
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

/// Frame 604:1740: three 350x330 cards at 20/114, 20/468 and 20/822, and the
/// 144x80 two-line "Выбрать тариф" at 236/730.
void main() {
  testWidgets('cards and the two-line action on the frame offsets',
      (tester) async {
    await pumpScreen(tester, const SubscriptionChangeScreen());
    final cards = find.byType(PlanCard);
    expect(cards, findsNWidgets(3));
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(20, 114));
    expect(tester.getRect(cards.at(0)).size, const Size(350, 330));
    expect(tester.getRect(cards.at(1)).top, 468);
    expect(tester.getRect(cards.at(2)).top, 822);
    expect(find.text('Движение вперед'), findsOneWidget);
    expect(find.text('53 BYN'), findsOneWidget);
    expect(find.text('Первый шаг'), findsOneWidget);
    expect(find.text(SubscriptionChangeScreen.confirmLabel), findsOneWidget);
    final action = tester.getRect(find.byType(TextButton));
    expect(action.topLeft, const Offset(236, 730));
    expect(action.size, const Size(144, 80));
  });

  testWidgets('a card tap selects it and the action reports the plan',
      (tester) async {
    String? picked;
    await pumpScreen(tester, SubscriptionChangeScreen(
        onConfirm: (p) => picked = p));
    await tester.tap(find.byType(PlanCard).at(1));
    await tester.pump();
    // The selected card carries the 2 px brand border.
    final selected = tester.widget<DecoratedBox>(find.descendant(
        of: find.byType(PlanCard).at(1),
        matching: find.byType(DecoratedBox)).first);
    final border = (selected.decoration as BoxDecoration).border!;
    expect(border.top.width, 2);
    expect(border.top.color, FigmaTokens.colorButtonBgDefault);

    await tester.tap(find.text(SubscriptionChangeScreen.confirmLabel));
    expect(picked, 'Движение вперед');
  });

  testWidgets('the trial card cannot be selected', (tester) async {
    String? picked;
    await pumpScreen(tester, SubscriptionChangeScreen(
        onConfirm: (p) => picked = p));
    // The trial card starts at 822, below the fold: bring it into view first.
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.byType(PlanCard).at(2));
    await tester.pump();
    await tester.tap(find.text(SubscriptionChangeScreen.confirmLabel));
    // The used trial cannot be chosen, so nothing is reported.
    expect(picked, isNull);
  });

  testWidgets('/settings/subscription/change route opens the screen',
      (tester) async {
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
