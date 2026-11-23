// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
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

/// Frame 300:4150: the same three 350x330 cards as 604:1740, at left 21.
void main() {
  testWidgets('three cards on the frame rows', (tester) async {
    await pumpScreen(tester, const SubscriptionCompletedScreen());
    final cards = find.byType(PlanCard);
    expect(cards, findsNWidgets(3));
    expect(tester.getRect(cards.at(0)).topLeft, const Offset(21, 114));
    expect(tester.getRect(cards.at(0)).size, const Size(350, 330));
    expect(tester.getRect(cards.at(1)).top, 468);
    expect(tester.getRect(cards.at(2)).top, 822);
    expect(find.text('Шаг за шагом'), findsOneWidget);
    expect(find.text('Движение вперед'), findsOneWidget);
  });

  testWidgets('/settings/subscription/completed route opens the screen', (tester) async {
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
