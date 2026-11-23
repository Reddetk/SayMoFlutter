// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/info_popup.dart';
import 'package:saymo_flutter/design_system/molecules/plan_card.dart';
import 'package:saymo_flutter/features/settings/subscription_completed_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 300:4150: the three cards at left 21, the dark 180x56 action at
/// 205/755 and the "Тариф активирован!" popup after the 1.5 s timeout.
void main() {
  testWidgets('cards and the dark action on the frame offsets', (tester) async {
    await pumpScreen(tester, const SubscriptionCompletedScreen());
    final cards = find.byType(PlanCard);
    expect(cards, findsNWidgets(3));
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(21, 114));
    expect(tester.getRect(cards.at(0)).size, const Size(350, 330));
    expect(tester.getRect(cards.at(1)).top, 468);
    expect(tester.getRect(cards.at(2)).top, 822);
    expect(find.text('Шаг за шагом'), findsOneWidget);
    expect(find.text('Движение вперед'), findsOneWidget);
    final action = tester.getRect(find.byType(TextButton));
    expect(action.topLeft, const Offset(205, 755));
    expect(action.size, const Size(180, 56));
    // The frame paints this action black.
    final material = tester.widget<Material>(find.descendant(
        of: find.byType(TextButton), matching: find.byType(Material)).first);
    expect(material.color, const Color(0xFF000000));
  });

  testWidgets('the activation popup appears after the timeout', (tester) async {
    var done = 0;
    await pumpScreen(tester, SubscriptionCompletedScreen(onDone: () => done++));
    expect(find.byKey(const Key('subscription-activated-popup')), findsNothing);
    await tester.pump(SubscriptionCompletedScreen.popupDelay);
    await tester.pump();
    expect(find.byKey(const Key('subscription-activated-popup')), findsOneWidget);
    expect(find.text(SubscriptionCompletedScreen.popupTitle), findsOneWidget);
    expect(find.text(SubscriptionCompletedScreen.popupText), findsOneWidget);
    final popup = tester.getRect(find.byKey(const Key('subscription-activated-popup')));
    expect(popup.size, const Size(287, 136));
    await tester.tap(find.byKey(const Key('subscription-activated-popup')));
    expect(done, 1);
  });

  testWidgets('the popup also opens on the dark action', (tester) async {
    await pumpScreen(tester, const SubscriptionCompletedScreen());
    await tester.tap(find.text(SubscriptionCompletedScreen.connectLabel));
    await tester.pump();
    expect(find.byType(InfoPopup), findsOneWidget);
  });

  testWidgets('/settings/subscription/completed route opens the screen',
      (tester) async {
    await pumpScreen(tester, const SubscriptionCompletedScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/subscription/completed');
    await tester.pumpAndSettle();
    expect(find.byType(SubscriptionCompletedScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
