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

/// Frame 660:1549, absolute art over the flow: path at -129/475, active lesson
/// 193 at 171/546, three completed nodes 137x148, help 195x57 at 174/765.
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

  testWidgets('completed lesson: 68 circle over a 137x72 label box', (tester) async {
    await tester.pumpWidget(host(
        const LessonNode(kind: LessonKind.completed, number: '1')));
    expect(tester.getSize(find.byType(LessonNode)), const Size(137, 148));
    expect(find.text('Занятие уже пройдено'), findsOneWidget);
    final label = tester.getRect(find.text('Занятие уже пройдено'));
    expect(label.height, 48);
  });

  testWidgets('map places the art at the frame offsets', (tester) async {
    await tester.pumpWidget(host(const LessonMap()));
    final map = tester.getRect(find.byType(LessonMap));
    expect(map.width, 390);
    final active = tester.getRect(find.ancestor(
        of: find.text('4'), matching: find.byType(LessonNode)));
    expect(active.topLeft, const Offset(171, 71));
    expect(find.text('Занятия'), findsOneWidget);
    expect(find.byType(SvgPicture), findsWidgets);
  });
}
