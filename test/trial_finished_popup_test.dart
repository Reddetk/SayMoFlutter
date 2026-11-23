// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/features/tutorial/trial_finished_popup.dart';
import 'package:saymo_flutter/features/tutorial/tutorial_creative_screen.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Popup/Buttons (509:957): 270x386, radius 20, the title at 24/24, the reason
/// at 24/136, the action at 24/226 and "Позже" at 24/298.
void main() {
  testWidgets('popup keeps the frame geometry', (tester) async {
    await pumpScreen(tester, const Scaffold(body: Center(
        child: TrialFinishedPopup())));
    final popup = tester.getRect(find.byType(TrialFinishedPopup));
    expect(popup.size, const Size(270, 386));
    expect(popup.topLeft, const Offset(60, 229));
    expect(tester.getRect(find.text(TrialFinishedPopup.title)).topLeft,
        const Offset(84, 253));
    expect(tester.getRect(find.text(TrialFinishedPopup.body)).topLeft,
        const Offset(84, 365));
    final buttons = tester.widgetList<AppButton>(find.byType(AppButton)).toList();
    expect(buttons.length, 2);
    expect(tester.getRect(find.byType(AppButton).first).topLeft,
        const Offset(84, 455));
    expect(tester.getRect(find.byType(AppButton).first).size,
        const Size(222, 56));
    expect(tester.getRect(find.byType(AppButton).last).topLeft,
        const Offset(84, 535));
  });

  testWidgets('the two actions report taps', (tester) async {
    var register = 0, later = 0;
    await pumpScreen(tester, TrialFinishedPopup(
        onRegister: () => register++, onLater: () => later++));
    await tester.tap(find.text(TrialFinishedPopup.registerLabel));
    await tester.tap(find.text(TrialFinishedPopup.laterLabel));
    expect(register, 1);
    expect(later, 1);
  });

  testWidgets('lesson 03 opens the popup instead of leaving the screen',
      (tester) async {
    var registers = 0;
    await pumpScreen(tester, TutorialCreativeScreen(
        onRegister: () => registers++, onLater: () {}));
    expect(find.byKey(const Key('finished-scrim')), findsNothing);
    await tester.tap(find.text(TutorialCreativeScreen.doneLabel));
    await tester.pump();
    expect(find.byKey(const Key('finished-scrim')), findsOneWidget);
    expect(find.byType(TrialFinishedPopup), findsOneWidget);
    await tester.tap(find.text(TrialFinishedPopup.registerLabel));
    expect(registers, 1);
  });
}
