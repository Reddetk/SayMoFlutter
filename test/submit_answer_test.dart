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

/// Frame 485:6999: the lesson text plus a 377x160 coach mark at 6/595 with two
/// 42x44 chevrons.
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

  testWidgets('lesson header and text match the frame', (tester) async {
    await pumpScreen(tester, const SubmitAnswerScreen());
    expect(tester.getRect(find.byKey(const Key('submit-back'))).topLeft,
        const Offset(24, 32));
    expect(tester.getRect(find.text('Занятие №1')).topLeft, const Offset(24, 80));
  });

  testWidgets('paperclip from 485:6999 is on the screen', (tester) async {
    var attaches = 0;
    await pumpScreen(tester, SubmitAnswerScreen(onAttach: () => attaches++));
    final clip = tester.getRect(find.byKey(const Key('lesson-attach')));
    expect(clip.topLeft, const Offset(305, 762));
    expect(clip.size, const Size(67, 67));
    await tester.tap(find.byKey(const Key('lesson-attach')));
    expect(attaches, 1);
  });

  testWidgets('hint chevrons report themselves; route opens', (tester) async {
    var prev = 0, next = 0;
    await pumpScreen(tester, SubmitAnswerScreen(
        onPrevHint: () => prev++, onNextHint: () => next++));
    await tester.tap(find.byKey(const Key('popup-prev')));
    await tester.tap(find.byKey(const Key('popup-next')));
    expect(prev, 1);
    expect(next, 1);
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/trial/submit-answer');
    await tester.pumpAndSettle();
    expect(find.byType(SubmitAnswerScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
