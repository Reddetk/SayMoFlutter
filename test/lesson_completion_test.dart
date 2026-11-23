// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/tutorial_popup.dart';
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

/// Frame 485:6878: the lesson text plus the smaller 319x136 coach mark at
/// 36/354, its text at 56/386 and chevrons at 56/412 and 293/400.
void main() {
  testWidgets('popup uses the smaller exported form', (tester) async {
    await pumpScreen(tester, const LessonCompletionScreen());
    final popup = tester.getRect(find.byType(TutorialPopup));
    expect(popup.topLeft, const Offset(36, 354));
    expect(popup.size, const Size(319, 136));
    expect(tester.getRect(find.text(LessonCompletionScreen.popupText)).topLeft,
        const Offset(56, 386));
    expect(tester.getRect(find.byKey(const Key('popup-prev'))).topLeft,
        const Offset(56, 412));
    expect(tester.getRect(find.byKey(const Key('popup-next'))).topLeft,
        const Offset(293, 400));
  });

  testWidgets('lesson header and route', (tester) async {
    await pumpScreen(tester, const LessonCompletionScreen());
    expect(tester.getRect(find.byKey(const Key('completion-back'))).topLeft,
        const Offset(24, 32));
    expect(tester.getRect(find.text('Занятие №1')).topLeft, const Offset(24, 80));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/tutorial/lesson-completion');
    await tester.pumpAndSettle();
    expect(find.byType(LessonCompletionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
