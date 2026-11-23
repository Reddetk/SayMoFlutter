// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_map.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_node.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_route.dart';
import 'package:saymo_flutter/features/home/home_screen.dart';

void main() {
  testWidgets('home: swiping the map moves the road and the lessons',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: HomeScreen(onMenu: () {}, onBannerTap: () {}, onLesson: (_) {}),
    ));
    await tester.pump();

    final state = tester.state<LessonRouteState>(find.byType(LessonRoute));
    final before = state.progress;
    final map = tester.getRect(find.byType(LessonMap));
    Rect lesson2() => tester.getRect(find.ancestor(
        of: find.text('2'), matching: find.byType(LessonNode)));
    final restTopLeft = lesson2().topLeft;

    // Drag starting on circle 2, inside the map, horizontally.
    final start = Offset(map.left + 60, map.top + 240);
    final gesture = await tester.startGesture(start);
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(12, 0));
      await tester.pump();
    }

    // The whole sheet follows the finger: the lesson circles move with the road.
    expect(lesson2().left, greaterThan(restTopLeft.dx + 40));
    expect(state.progress, greaterThan(before));
    expect(state.dragPhase, isNot(0));

    await gesture.up();
    // The sheet eases back to the exported layout.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(lesson2().topLeft, restTopLeft);
  });

  testWidgets('home: the pan resists past the limit', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: HomeScreen(onMenu: () {}, onBannerTap: () {}, onLesson: (_) {}),
    ));
    await tester.pump();

    final map = tester.getRect(find.byType(LessonMap));
    final sheet = tester.widget<Transform>(
        find.byKey(const Key('lesson-map-sheet')));
    expect(sheet.transform.getTranslation().x, 0);

    final gesture = await tester.startGesture(Offset(map.left + 60, map.top + 240));
    for (var i = 0; i < 30; i++) {
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    final pulled = tester.widget<Transform>(
        find.byKey(const Key('lesson-map-sheet'))).transform.getTranslation().x;
    // 600 px of finger travel stops at the rubber band, not at 600.
    expect(pulled, greaterThan(LessonMapBody.panLimit));
    expect(pulled, lessThanOrEqualTo(LessonMapBody.panMax));

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Transform>(
        find.byKey(const Key('lesson-map-sheet'))).transform.getTranslation().x, 0);
  });
}
