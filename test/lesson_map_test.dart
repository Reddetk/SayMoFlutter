// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_map.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_node.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)));

/// Frame 660:1549 as it currently renders: a path at -129/475, the active
/// lesson 193 at 171/546, three 68 circles and the locked circle at 330/510.
/// The component frames still contain label text, but the instances hide it: the
/// exported frame shows the circles only, and the labels appear as feedback when
/// a lesson is tapped (documentation: "Вы с этим уже справились").
void main() {
  testWidgets('active lesson: 193 circle, display-size number', (tester) async {
    await tester.pumpWidget(host(const LessonNode(
        kind: LessonKind.active, number: '4')));
    expect(tester.getSize(find.byType(LessonNode)), const Size(193, 193));
    final circle = tester.widget<DecoratedBox>(find.descendant(
        of: find.byType(LessonNode), matching: find.byType(DecoratedBox)).first);
    expect((circle.decoration as BoxDecoration).color, const Color(0xFF868AAF));
    final number = tester.widget<Text>(find.text('4'));
    expect(number.style!.fontSize, 128);
  });

  testWidgets('completed lesson: one 68 circle, label only for a11y',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(
        const LessonNode(kind: LessonKind.completed, number: '1')));
    expect(tester.getSize(find.byType(LessonNode)), const Size(68, 68));
    // No permanent caption: the frame draws only the circle.
    expect(find.text('Занятие уже пройдено'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Занятие уже пройдено')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('map places the art at the frame offsets', (tester) async {
    await tester.pumpWidget(host(const LessonMap()));
    final map = tester.getRect(find.byType(LessonMap));
    expect(map.width, 390);

    Rect node(String number) => tester.getRect(
        find.ancestor(of: find.text(number), matching: find.byType(LessonNode)));

    // Circles, not component frames: the label part of each component is hidden.
    expect(node('1').topLeft, const Offset(-8, 279));
    expect(node('2').topLeft, const Offset(25, 200));
    expect(node('3').topLeft, const Offset(100, 171));
    expect(node('4').topLeft, const Offset(171, 71));
    expect(node('5').topLeft, const Offset(330, 35));
    expect(find.text('Занятия'), findsOneWidget);
    expect(find.byType(SvgPicture), findsWidgets);
  });
}
