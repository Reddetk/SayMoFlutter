// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_controls.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
import 'package:saymo_flutter/features/tutorial/trial_lesson_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frames 531:1205 and 531:1295: 143 px band, back at 24/32, the title centred
/// at 24/80, the rich body at 25/157 (343 wide), the paperclip at 305/762.
void main() {
  testWidgets('lesson 01 band, title and body', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    expect(tester.getRect(find.byKey(const Key('lesson-back'))).topLeft,
        const Offset(24, 32));
    final title = tester.getRect(find.ancestor(
        of: find.text('Занятие №1'), matching: find.byType(AppText)));
    expect(title.topLeft, const Offset(24, 80));
    expect(title.width, 342);
    final body = tester.getRect(find.byKey(const Key('lesson-body')));
    expect(body.topLeft, const Offset(25, 157));
    expect(body.width, 343);
    expect(find.textContaining('Произнесите вслух', findRichText: true),
        findsWidgets);
    expect(tester.getRect(find.byKey(const Key('lesson-attach'))).topLeft,
        const Offset(305, 762));
  });

  testWidgets('the clip morphs and the photo sheet rises from the bottom',
      (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    expect(find.byKey(const Key('attach-popup')), findsNothing);
    // The clip starts as the exported 67x65 circle at 305/762.
    expect(tester.getRect(find.byKey(const Key('lesson-attach'))).topLeft,
        const Offset(305, 762));

    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    // Mid-flight: the action is already wider and the sheet is on its way up.
    final growing = tester.getRect(find.byKey(const Key('lesson-attach')));
    expect(growing.width, greaterThan(67));
    expect(growing.width, lessThan(246));
    final flying = tester.getRect(find.byKey(const Key('attach-popup')));
    expect(flying.top, greaterThan(436));
    expect(flying.top, lessThan(844));

    await tester.pumpAndSettle();
    // The clip has grown into the 246x56 action, anchored to the right edge.
    final action = tester.getRect(find.byKey(const Key('lesson-attach')));
    expect(action.size, const Size(246, 56));
    expect(action.topLeft, const Offset(126, 767));
    expect(tester.getRect(find.byKey(const Key('lesson-attach'))).size,
        const Size(246, 56));
    expect(find.byKey(const Key('lesson-attach-done')), findsOneWidget);
    // The sheet rests at the bottom of the screen: 407x408 at 436.
    final sheet = tester.getRect(find.byKey(const Key('attach-popup')));
    expect(sheet.topLeft, const Offset(-8, 436));
    expect(sheet.size, const Size(407, 408));
    expect(find.byKey(const Key('attach-scrim')), findsOneWidget);
  });

  testWidgets('closing the sheet keeps the action, the action reopens it',
      (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('attach-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('attach-popup')), findsNothing);
    // The clip stays expanded after the sheet is dismissed.
    expect(tester.getRect(find.byKey(const Key('lesson-attach'))).size,
        const Size(246, 56));

    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('attach-popup')), findsOneWidget);
  });

  testWidgets('the sheet action submits and reports the upload',
      (tester) async {
    var uploaded = 0;
    await pumpScreen(tester, TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne,
        onUploadDone: () => uploaded++));
    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(LessonAttachButton.doneLabel).last);
    await tester.pumpAndSettle();
    expect(uploaded, 1);
  });

  testWidgets('lesson 02 uses the same layout at 23/156', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №2', runs: trialLessonTwo,
        bodyLeft: 23, bodyTop: 156));
    final title = tester.getRect(find.text('Занятие №2'));
    expect(title.top, 80);
    expect(tester.getRect(find.byKey(const Key('lesson-body'))).topLeft,
        const Offset(23, 156));
  });

  testWidgets('both routes open the screen', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/trial/lesson-01');
    await tester.pumpAndSettle();
    expect(find.text('Занятие №1'), findsOneWidget);
    nav.pop();
    await tester.pumpAndSettle();
    nav.pushNamed('/trial/lesson-02');
    await tester.pumpAndSettle();
    expect(find.text('Занятие №2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
