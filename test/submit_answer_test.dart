// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/tutorial_popup.dart';
import 'package:saymo_flutter/features/tutorial/submit_answer_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 485:6999: the lesson page under a 50% scrim, the popup at 6/595 and
/// the paperclip at 305/762.
void main() {
  testWidgets('popup sits at 6/595 and shows its text', (tester) async {
    await pumpScreen(tester, const SubmitAnswerScreen());
    final popup = tester.getRect(find.byType(TutorialPopup));
    expect(popup.topLeft, const Offset(6, 595));
    expect(popup.size, const Size(377, 160));
    expect(find.text(SubmitAnswerScreen.popupText), findsOneWidget);
    expect(tester.getRect(find.text(SubmitAnswerScreen.popupText)).topLeft,
        const Offset(84, 627));
    expect(tester.getRect(find.byKey(const Key('popup-prev'))).topLeft,
        const Offset(26, 653));
    expect(tester.getRect(find.byKey(const Key('popup-next'))).topLeft,
        const Offset(321, 653));
  });

  testWidgets('scrim dims the page, the paperclip is on top', (tester) async {
    var attaches = 0;
    await pumpScreen(tester, SubmitAnswerScreen(onAttach: () => attaches++));
    final scrim = tester.getRect(find.byKey(const Key('submit-scrim')));
    expect(scrim.topLeft, const Offset(-8, 0));
    expect(scrim.size, const Size(406, 844));
    final clip = tester.getRect(find.byKey(const Key('lesson-attach')));
    expect(clip.topLeft, const Offset(305, 762));
    await tester.tap(find.byKey(const Key('lesson-attach')));
    expect(attaches, 1);
  });

  testWidgets('lesson body and title are behind the popup', (tester) async {
    await pumpScreen(tester, const SubmitAnswerScreen());
    expect(tester.getRect(find.byKey(const Key('lesson-body'))).topLeft,
        const Offset(25, 165));
    expect(find.text('Занятие №1'), findsOneWidget);
  });

  testWidgets('/trial/submit-answer route opens the screen', (tester) async {
    await pumpScreen(tester, const SubmitAnswerScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/trial/submit-answer');
    await tester.pumpAndSettle();
    expect(find.byType(SubmitAnswerScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
