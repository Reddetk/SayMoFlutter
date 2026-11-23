// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/foundation/app_motion.dart';
import 'package:saymo_flutter/design_system/foundation/glow_pulse.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_node.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_map.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_route.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: child)));

const _stops = [
  RouteStop(center: Offset(26, 313), kind: LessonKind.completed),
  RouteStop(center: Offset(59, 234), kind: LessonKind.completed),
  RouteStop(center: Offset(134, 205), kind: LessonKind.completed),
  RouteStop(center: Offset(267.5, 167.5), kind: LessonKind.active),
  RouteStop(center: Offset(364, 69), kind: LessonKind.locked),
];

double glowAlpha(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(find.byKey(GlowPulse.glowKey));
  return ((box.decoration as BoxDecoration).boxShadow!.first.color).a;
}

void main() {
  tearDown(() => AppMotion.debugForceAmbient = null);

  testWidgets('a swipe on the map moves the light and the dash phase',
      (tester) async {
    await tester.pumpWidget(host(const SizedBox(
        width: 390, height: 371, child: LessonMap())));
    final state = tester.state<LessonRouteState>(find.byType(LessonRoute));
    final before = state.progress;

    // The drag starts on the active circle: the map listener is above the
    // circles, so the road moves even when the finger is on a lesson.
    await tester.drag(find.byType(LessonMap), const Offset(80, 0));
    await tester.pump();

    expect(state.progress, greaterThan(before));
    expect(state.dragPhase, isNot(0));
    expect(state.dragging, isFalse);
  });

  testWidgets('lesson taps still work next to the map swipe', (tester) async {
    String? lesson;
    await tester.pumpWidget(host(SizedBox(
        width: 390, height: 371,
        child: LessonMap(onLesson: (id) => lesson = id))));
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(lesson, '3');
  });

  testWidgets('without ambient motion the route does not drift', (tester) async {
    await tester.pumpWidget(host(const SizedBox(
        width: 390, height: 371,
        child: LessonRoute(stops: _stops))));
    final state = tester.state<LessonRouteState>(find.byType(LessonRoute));
    final before = state.phase;
    await tester.pump(const Duration(seconds: 2));
    expect(state.phase, before);
  });

  testWidgets('the halo breathes when ambient motion is on', (tester) async {
    AppMotion.debugForceAmbient = true;
    await tester.pumpWidget(host(const GlowPulse(
        color: Color(0xFF1A4C3A),
        child: SizedBox(key: Key('plain'), width: 100, height: 40))));
    final start = glowAlpha(tester);
    await tester.pump(const Duration(seconds: 2));
    final later = glowAlpha(tester);
    expect(later, greaterThan(start));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reduce motion keeps the halo at its minimum', (tester) async {
    AppMotion.debugForceAmbient = true;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Scaffold(body: Center(child: GlowPulse(
            color: Color(0xFF1A4C3A), minAlpha: 0.08,
            child: SizedBox(width: 100, height: 40)))),
      ),
    ));
    final start = glowAlpha(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(glowAlpha(tester), start);
    expect(start, 0.08);
  });
}
