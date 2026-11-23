// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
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

/// Frames 531:1205 and 531:1295 share the layout: back at 24/32, the number at
/// 24/80 and the task text in a 343 block at 25/157 (lesson 01) or 23/156.
void main() {
  testWidgets('lesson 01 rows and text', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', body: TrialLessonScreen.taskOne));
    expect(tester.getRect(find.byKey(const Key('lesson-back'))).topLeft,
        const Offset(24, 32));
    expect(tester.getRect(find.text('Занятие №1')).topLeft, const Offset(24, 80));
    final body = tester.getRect(find.text(TrialLessonScreen.taskOne));
    expect(body.topLeft, const Offset(25, 157));
    expect(body.width, 343);
  });

  testWidgets('lesson 02 rows and text', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №2', body: TrialLessonScreen.taskTwo,
        bodyLeft: 23, bodyTop: 156));
    expect(tester.getRect(find.text('Занятие №2')).topLeft, const Offset(24, 80));
    final body = tester.getRect(find.text(TrialLessonScreen.taskTwo));
    expect(body.topLeft, const Offset(23, 156));
    expect(body.width, 343);
  });

  testWidgets('both routes open the screen', (tester) async {
    await pumpScreen(tester, const TrialLessonScreen(
        number: 'Занятие №1', body: TrialLessonScreen.taskOne));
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
