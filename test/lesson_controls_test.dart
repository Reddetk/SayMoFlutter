// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_controls.dart';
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

/// The Trial frames export a 44x44 hint at 322/32 and a 67x65 attach circle at
/// 305/762. Figma will not hand those nodes over (docs/qa/icon-export-gap.md),
/// so the controls are Material glyphs at the exported frames.
void main() {
  testWidgets('lesson 01 carries hint and attach at the frame offsets', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    final hint = tester.getRect(find.byType(LessonHintButton));
    expect(hint.topLeft, const Offset(322, 32));
    expect(hint.size, const Size(44, 44));
    final attach = tester.getRect(find.byType(LessonAttachButton));
    expect(attach.topLeft, const Offset(305, 762));
    // Frame 531:1210 is 67 wide and 65 tall.
    expect(attach.size, const Size(67, 65));
  });

  testWidgets('the creative screen has the hint but no attach', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    expect(find.byType(LessonHintButton), findsOneWidget);
    expect(tester.getRect(find.byType(LessonHintButton)).topLeft,
        const Offset(322, 32));
    expect(find.byType(LessonAttachButton), findsNothing);
  });

  testWidgets('submit-answer keeps the hint control', (tester) async {
    await pumpScreen(tester, const SubmitAnswerScreen());
    expect(find.byType(LessonHintButton), findsOneWidget);
  });

  testWidgets('both controls report taps', (tester) async {
    var hint = 0, attach = 0;
    await pumpScreen(tester, TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne,
        onHint: () => hint++, onAttach: () => attach++));
    await tester.tap(find.byKey(const Key('lesson-hint')));
    await tester.tap(find.byKey(const Key('lesson-attach')));
    expect(hint, 1);
    expect(attach, 1);
  });
}
