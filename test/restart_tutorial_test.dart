// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/tutorial_popup.dart';
import 'package:saymo_flutter/features/tutorial/restart_tutorial_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 485:7026: header at 25/32 and the 377x160 restart hint popup at 7/154.
void main() {
  testWidgets('popup and header match the frame', (tester) async {
    await pumpScreen(tester, const RestartTutorialScreen());
    final popup = tester.getRect(find.byType(TutorialPopup));
    expect(popup.topLeft, const Offset(7, 154));
    expect(popup.size, const Size(377, 160));
    expect(find.text(RestartTutorialScreen.popupText), findsOneWidget);
    expect(tester.getRect(find.text(RestartTutorialScreen.popupText)).topLeft,
        const Offset(85, 186));
    expect(tester.getRect(find.byKey(const Key('restart-back'))).topLeft,
        const Offset(25, 32));
    expect(tester.getRect(find.text('Занятие №1')).topLeft, const Offset(25, 80));
  });

  testWidgets('route opens the screen', (tester) async {
    await pumpScreen(tester, const RestartTutorialScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/tutorial/restart');
    await tester.pumpAndSettle();
    expect(find.byType(RestartTutorialScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
