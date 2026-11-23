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

/// Frames 519:3572 / 519:3600 / 604:1938: header at 12/30, a 281-wide notice in
/// a 160 box at 55/298 (299 for the downgrade) and "Подтвердить" 187x56 at
/// 102/490 (491).
void main() {
  testWidgets('upgrade rows and text', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(
        notice: PlanNotice.upgrade));
    expect(find.text(PlanChangeNoticeScreen.upgradeText), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('upgrade-back'))).topLeft,
        const Offset(12, 30));
    expect(tester.getRect(find.text(PlanChangeNoticeScreen.upgradeText)).top, 298);
    expect(tester.getRect(find.byType(TextButton)).topLeft, const Offset(102, 490));
    expect(tester.getRect(find.byType(TextButton)).size, const Size(187, 56));
  });

  testWidgets('downgrade rows and text', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(
        notice: PlanNotice.downgrade));
    expect(find.text(PlanChangeNoticeScreen.downgradeText), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('downgrade-back'))).topLeft,
        const Offset(12, 30));
    expect(tester.getRect(find.text(PlanChangeNoticeScreen.downgradeText)).top, 299);
    expect(tester.getRect(find.byType(TextButton)).top, 491);
  });

  testWidgets('the downgrade confirm opens the scheduled popup', (tester) async {
    var done = 0;
    await pumpScreen(tester, PlanChangeNoticeScreen(
        notice: PlanNotice.downgrade, onDone: () => done++));
    expect(find.byKey(const Key('plan-notice-popup')), findsNothing);
    await tester.tap(find.text(PlanChangeNoticeScreen.confirmLabel));
    await tester.pump();
    expect(find.text(PlanChangeNoticeScreen.scheduledTitle), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('plan-notice-popup'))).size,
        const Size(226, 128));
    await tester.tap(find.byKey(const Key('plan-notice-popup')));
    expect(done, 1);
  });

  testWidgets('the updated notice shows its popup after the timeout',
      (tester) async {
    var done = 0;
    await pumpScreen(tester, PlanChangeNoticeScreen(
        notice: PlanNotice.updated, onDone: () => done++));
    expect(find.text(PlanChangeNoticeScreen.updatedTitle), findsNothing);
    await tester.pump(PlanChangeNoticeScreen.updatedDelay);
    await tester.pump();
    expect(find.text(PlanChangeNoticeScreen.updatedTitle), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('plan-notice-popup'))).size,
        const Size(228, 96));
    await tester.tap(find.byKey(const Key('plan-notice-popup')));
    expect(done, 1);
  });

  testWidgets('all three routes open the screen', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(
        notice: PlanNotice.upgrade));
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
    nav.pop();
    await tester.pumpAndSettle();
    nav.pushNamed('/settings/subscription/updated');
    await tester.pumpAndSettle();
    expect(find.text(PlanChangeNoticeScreen.upgradeText), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
