// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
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

  testWidgets('paperclip opens the photo popup from frame 264', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', runs: trialLessonOne));
    expect(find.byKey(const Key('attach-popup')), findsNothing);
    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pump();
    expect(find.byKey(const Key('attach-popup')), findsOneWidget);
    expect(find.text('Занятие выполнено'), findsOneWidget);
    expect(find.byKey(const Key('attach-scrim')), findsOneWidget);
    await tester.tap(find.byKey(const Key('attach-close')));
    await tester.pump();
    expect(find.byKey(const Key('attach-popup')), findsNothing);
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
