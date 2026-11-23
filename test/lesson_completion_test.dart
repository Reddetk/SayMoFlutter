// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/tutorial_popup.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
import 'package:saymo_flutter/features/tutorial/lesson_completion_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 485:6878: the lesson page under the 50% scrim, the 319x136 coach mark
/// at 36/354 with one right arrow, and the paperclip at 305/762.
void main() {
  testWidgets('popup keeps the frame geometry and hides the left arrow',
      (tester) async {
    await pumpScreen(tester, const LessonCompletionScreen());
    final popup = tester.getRect(find.byType(TutorialPopup));
    expect(popup.topLeft, const Offset(36, 354));
    expect(popup.size, const Size(319, 136));
    expect(tester.getRect(find.text(LessonCompletionScreen.popupText)).topLeft,
        const Offset(56, 386));
    // The frame hides the back arrow; only the forward one is drawn.
    expect(find.byKey(const Key('popup-prev')), findsNothing);
    expect(tester.getRect(find.byKey(const Key('popup-next'))).topLeft,
        const Offset(293, 400));
  });

  testWidgets('lesson page, scrim and paperclip', (tester) async {
    var next = 0;
    await pumpScreen(tester, LessonCompletionScreen(onNextHint: () => next++));
    expect(tester.getRect(find.byKey(const Key('lesson-back'))).topLeft,
        const Offset(24, 32));
    final title = tester.getRect(find.ancestor(
        of: find.text('Занятие №1'), matching: find.byType(AppText)));
    expect(title.topLeft, const Offset(24, 80));
    expect(title.width, 342);
    expect(tester.getRect(find.byKey(const Key('lesson-body'))).topLeft,
        const Offset(25, 165));
    final scrim = tester.getRect(find.byKey(const Key('completion-scrim')));
    expect(scrim.topLeft, const Offset(-8, 0));
    expect(scrim.size, const Size(406, 844));
    expect(tester.getRect(find.byKey(const Key('lesson-attach'))).topLeft,
        const Offset(305, 762));
    await tester.tap(find.byKey(const Key('popup-next')));
    expect(next, 1);
  });

  testWidgets('route opens the screen', (tester) async {
    await pumpScreen(tester, const LessonCompletionScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/tutorial/lesson-completion');
    await tester.pumpAndSettle();
    expect(find.byType(LessonCompletionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
