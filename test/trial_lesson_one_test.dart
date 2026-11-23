// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/features/tutorial/trial_lesson_one_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 531:1205: back at 24/32, 'Занятие №1' at 24/80 and the exported task
/// text in a 343-wide block at 25/157.
void main() {
  testWidgets('rows and text match the frame', (tester) async {
    await pumpScreen(tester, const TrialLessonOneScreen());
    expect(find.text(TrialLessonOneScreen.lessonTitle), findsOneWidget);
    expect(find.text(TrialLessonOneScreen.body), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('lesson-01-back'))).topLeft,
        const Offset(24, 32));
    expect(tester.getRect(find.text(TrialLessonOneScreen.lessonTitle)).topLeft,
        const Offset(24, 80));
    final body = tester.getRect(find.text(TrialLessonOneScreen.body));
    expect(body.topLeft, const Offset(25, 157));
    expect(body.width, 343);
  });

  testWidgets('/trial/lesson-01 route opens the screen', (tester) async {
    await pumpScreen(tester, const TrialLessonOneScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/trial/lesson-01');
    await tester.pumpAndSettle();
    expect(find.byType(TrialLessonOneScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
