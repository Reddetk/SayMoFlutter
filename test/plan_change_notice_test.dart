// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/features/settings/plan_change_notice_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frames 519:3572 / 519:3600: header at 12/30, a 281-wide notice in a 160 box
/// at 55/298 (298/299) and 'Подтвердить' 187x56 at 102/490 (491).
void main() {
  testWidgets('upgrade rows and text', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(upgrade: true));
    expect(find.text(PlanChangeNoticeScreen.upgradeText), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('upgrade-back'))).topLeft,
        const Offset(12, 30));
    expect(tester.getRect(find.text(PlanChangeNoticeScreen.upgradeText)).top, 298);
    expect(tester.getRect(find.text('Подтвердить')).top, 506);
  });

  testWidgets('downgrade rows and text', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(upgrade: false));
    expect(find.text(PlanChangeNoticeScreen.downgradeText), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('downgrade-back'))).topLeft,
        const Offset(12, 30));
    expect(tester.getRect(find.text(PlanChangeNoticeScreen.downgradeText)).top, 299);
    expect(tester.getRect(find.text('Подтвердить')).top, 507);
  });

  testWidgets('both routes open the screen', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(upgrade: true));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/settings/subscription/upgrade');
    await tester.pumpAndSettle();
    expect(find.text(PlanChangeNoticeScreen.upgradeText), findsOneWidget);
    nav.pop();
    await tester.pumpAndSettle();
    nav.pushNamed('/settings/subscription/downgrade');
    await tester.pumpAndSettle();
    expect(find.text(PlanChangeNoticeScreen.downgradeText), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
