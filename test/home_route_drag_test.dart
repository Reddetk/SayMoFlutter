// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_map.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_route.dart';
import 'package:saymo_flutter/features/home/home_screen.dart';

void main() {
  testWidgets('home: swiping the map over a lesson moves the road', (tester) async {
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
    // Drag starting on circle 2, inside the map, horizontally.
    final start = Offset(map.left + 60, map.top + 240);
    final gesture = await tester.startGesture(start);
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(12, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pump();

    expect(state.progress, greaterThan(before));
    expect(state.dragPhase, isNot(0));
  });
}
