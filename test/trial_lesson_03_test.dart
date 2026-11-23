// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/features/tutorial/tutorial_creative_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 509:911: the creative-lesson layout plus a 246x56 'Занятие выполнено'
/// action at 72/767.
void main() {
  testWidgets('lesson 03 shows the completion action at 72/767', (tester) async {
    await pumpScreen(tester, TutorialCreativeScreen(onDone: () {}));
    expect(find.text(TutorialCreativeScreen.doneLabel), findsOneWidget);
    final button = tester.getRect(find.byType(AppButton));
    expect(button.topLeft, const Offset(72, 767));
    expect(button.size, const Size(246, 56));
  });

  testWidgets('the fourth screenshot is reachable by scrolling', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    // The frame's image 4 ends at 866, 22 px below the 844 viewport; the page
    // used to be a fixed 844 box in a scroll view, so it could not scroll.
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThanOrEqualTo(22));
  });

  testWidgets('the creative screen keeps no action without onDone', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('the action reports taps and the route opens', (tester) async {
    var done = 0;
    await pumpScreen(tester, TutorialCreativeScreen(onDone: () => done++));
    await tester.tap(find.text(TutorialCreativeScreen.doneLabel));
    expect(done, 1);
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/trial/lesson-03');
    await tester.pumpAndSettle();
    expect(find.byType(TutorialCreativeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
