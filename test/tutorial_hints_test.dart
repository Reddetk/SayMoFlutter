// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/features/tutorial/lesson_completion_screen.dart';
import 'package:saymo_flutter/features/tutorial/restart_tutorial_screen.dart';
import 'package:saymo_flutter/features/tutorial/submit_answer_screen.dart';
import 'package:saymo_flutter/features/tutorial/trial_lesson_screen.dart';
import 'package:saymo_flutter/main.dart';

class _Spy extends NavigatorObserver {
  final List<String> stack = [];
  String? get current => stack.isEmpty ? null : stack.last;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.add(route.settings.name ?? '?');
  }
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (stack.isNotEmpty) stack.removeLast();
  }
}

/// The coach-mark chain of the live file:
/// 485:6878 -> 485:6999 -> 485:7026 -> 531:1205, with one arrow back.
void main() {
  testWidgets('hint arrows walk the chain and back', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final spy = _Spy();
    await tester.pumpWidget(SayMoApp(loadFonts: false, navigatorObservers: [spy]));
    await tester.pump(const Duration(milliseconds: 300));

    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('/tutorial/lesson-completion');
    await tester.pumpAndSettle();
    expect(find.byType(LessonCompletionScreen), findsOneWidget);

    // Step 1 has a single forward arrow.
    expect(find.byKey(const Key('popup-prev')), findsNothing);
    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pumpAndSettle();
    expect(spy.current, '/trial/submit-answer');
    expect(find.byType(SubmitAnswerScreen), findsOneWidget);

    // Step 2: forward to the restart hint.
    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pumpAndSettle();
    expect(spy.current, '/tutorial/restart');
    expect(find.byType(RestartTutorialScreen), findsOneWidget);

    // Step 3: forward to the first lesson.
    await tester.tap(find.byKey(const Key('popup-next')));
    await tester.pumpAndSettle();
    expect(spy.current, '/trial/lesson-01');
    expect(find.byType(TrialLessonScreen), findsOneWidget);

    // Step 3 back goes to Submit Answer, and its back goes to the completion.
    nav.pushNamed('/tutorial/restart');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('popup-prev')));
    await tester.pumpAndSettle();
    expect(spy.current, '/trial/submit-answer');
    await tester.tap(find.byKey(const Key('popup-prev')));
    await tester.pumpAndSettle();
    expect(spy.current, '/tutorial/lesson-completion');
  });
}
