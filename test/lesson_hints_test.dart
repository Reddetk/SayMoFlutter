// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/features/tutorial/lesson_completion_screen.dart';
import 'package:saymo_flutter/features/tutorial/lesson_hints.dart';
import 'package:saymo_flutter/features/tutorial/restart_tutorial_screen.dart';
import 'package:saymo_flutter/features/tutorial/submit_answer_screen.dart';
import 'package:saymo_flutter/features/tutorial/trial_lesson_screen.dart';
import 'package:saymo_flutter/features/tutorial/tutorial_creative_screen.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// The bulb opens the three coach marks of the live file on any lesson.
void main() {
  testWidgets('the bulb opens the walkthrough on lesson 01', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    expect(find.byKey(const Key('hint-popup')), findsNothing);
    await tester.tap(find.byKey(const Key('lesson-hint')));
    await tester.pump();

    expect(find.byKey(const Key('hint-scrim')), findsOneWidget);
    final popup = tester.getRect(find.byKey(const Key('hint-popup')));
    expect(popup.topLeft, const Offset(6, 595));
    expect(popup.size, const Size(377, 160));
    expect(find.text(lessonHints.first.text), findsOneWidget);
    // The first step has no back arrow (frame 485:6878).
    expect(find.byKey(const Key('popup-prev')), findsNothing);
    // The paperclip the second step talks about stays above the scrim.
    expect(tester.getRect(find.byKey(const Key('hint-attach'))).topLeft,
        const Offset(305, 762));
  });

  testWidgets('arrows walk the three steps and the last one closes',
      (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    await tester.tap(find.byKey(const Key('lesson-hint')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pump();
    expect(find.text(lessonHints[1].text), findsOneWidget);
    expect(find.byKey(const Key('popup-prev')), findsOneWidget);

    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pump();
    expect(find.text(lessonHints[2].text), findsOneWidget);

    // Back goes one step, not out of the walkthrough.
    await tester.tap(find.byKey(const Key('popup-prev')));
    await tester.pump();
    expect(find.text(lessonHints[1].text), findsOneWidget);

    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pump();
    expect(find.byKey(const Key('hint-popup')), findsNothing);
  });

  testWidgets('tapping the dimmed page closes the walkthrough', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    await tester.tap(find.byKey(const Key('lesson-hint')));
    await tester.pump();
    await tester.tapAt(const Offset(40, 200));
    await tester.pump();
    expect(find.byKey(const Key('hint-popup')), findsNothing);
  });

  testWidgets('the creative lesson carries the same bulb', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    await tester.tap(find.byKey(const Key('lesson-hint')));
    await tester.pump();
    expect(find.text(lessonHints.first.text), findsOneWidget);
  });

  testWidgets('the coach-mark screens open the walkthrough too', (tester) async {
    final screens = <Widget>[
      const SubmitAnswerScreen(),
      const LessonCompletionScreen(),
      const RestartTutorialScreen(),
    ];
    final ownScrims = <Key>[
      const Key('submit-scrim'),
      const Key('completion-scrim'),
      const Key('restart-scrim'),
    ];
    for (var i = 0; i < screens.length; i++) {
      await pumpScreen(tester, screens[i]);
      expect(find.byKey(ownScrims[i]), findsOneWidget);
      await tester.tap(find.byKey(const Key('lesson-hint')));
      await tester.pump();
      expect(find.byKey(const Key('hint-popup')), findsOneWidget,
          reason: '${screens[i].runtimeType} must answer the bulb');
      // Their own coach mark steps aside while the walkthrough is open.
      expect(find.byKey(ownScrims[i]), findsNothing);
    }
  });
}
