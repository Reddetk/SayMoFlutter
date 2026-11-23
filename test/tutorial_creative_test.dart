// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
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

/// Frame 509:860: header texts at 24/80 and 98/123, the intro in a 96 box at
/// 21/193, four exported screenshots at 305, 431, 552 and 765.
void main() {
  testWidgets('rows and texts match the frame', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    expect(find.text('Занятие №3'), findsOneWidget);
    expect(find.text('Творческое'), findsOneWidget);
    expect(find.text(TutorialCreativeScreen.intro), findsOneWidget);
    expect(find.text(TutorialCreativeScreen.task), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('tutorial-back'))).topLeft,
        const Offset(24, 32));
    final title = tester.getRect(find.ancestor(
        of: find.text('Занятие №3'), matching: find.byType(AppText)));
    expect(title.topLeft, const Offset(24, 80));
    expect(title.width, 342);
    final kind = tester.getRect(find.ancestor(
        of: find.text('Творческое'), matching: find.byType(AppText)));
    expect(kind.topLeft, const Offset(24, 123));
    expect(kind.width, 342);    expect(tester.getRect(find.text(TutorialCreativeScreen.intro)).top, 193);
    expect(tester.getRect(find.text(TutorialCreativeScreen.task)).top, 685);
  });

  testWidgets('the four exported exercise images are placed', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    final images = find.byType(Image);
    expect(images, findsNWidgets(4));
    expect(tester.getRect(images.at(0)).topLeft, const Offset(20, 305));
    expect(tester.getRect(images.at(0)).size, const Size(350, 114));
    expect(tester.getRect(images.at(1)).top, 431);
    expect(tester.getRect(images.at(2)).top, 552);
    expect(tester.getRect(images.at(3)).top, 765);
  });

  testWidgets('/tutorial/creative route opens the screen', (tester) async {
    await pumpScreen(tester, const TutorialCreativeScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/tutorial/creative');
    await tester.pumpAndSettle();
    expect(find.byType(TutorialCreativeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
