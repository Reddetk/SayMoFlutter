// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/glass_bar.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_node.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)));

/// Frame 660:1549 leftovers: the locked lesson (660:1640: a 68 circle at
/// 330/510, its caption is a component state the frame does not show) and the
/// glass strip (660:1634: 355x35 at 18/305).
void main() {
  testWidgets('locked lesson: one 68 circle, caption only for a11y',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(host(const LessonNode(
        kind: LessonKind.locked, number: '5',
        label: 'Это занятие откроется через Х дней')));
    expect(tester.getSize(find.byType(LessonNode)), const Size(68, 68));
    final circle = tester.widget<Container>(find.byKey(const Key('lesson-locked-circle')));
    expect((circle.decoration! as BoxDecoration).color, const Color(0xFFB6B8CD));
    expect(tester.getSize(find.byKey(const Key('lesson-locked-circle'))),
        const Size(68, 68));
    expect(find.text('Это занятие откроется через Х дней'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Это занятие откроется')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('glass strip is 355x35 and blurs what is under it', (tester) async {
    await tester.pumpWidget(host(const GlassBar()));
    final bar = tester.getRect(find.byType(GlassBar));
    expect(bar.size, const Size(355, 35));
    final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
    expect(filter.filter, isA<ImageFilter>());
    final tint = tester.widget<DecoratedBox>(find.byKey(const Key('glass-tint')));
    final color = (tint.decoration! as BoxDecoration).color!;
    expect(color.a, closeTo(0.35, 0.01));
  });
}
