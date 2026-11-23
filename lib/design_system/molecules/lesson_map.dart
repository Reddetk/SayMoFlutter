import 'dart:math' as math;

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../typography/app_text.dart';
import 'help_button.dart';
import 'lesson_node.dart';
import 'lesson_route.dart';

/// The lesson map of frame 660:1549, reproduced as absolute art below the
/// counters: the exported path at -129, the heading at 22/74 and the lesson
/// circles at their exported offsets (frame y minus the map top 475).
///
/// The map is 390x371: the frame's art continues to y=846, so anything below
/// that is clipped, exactly like the screen.
class LessonMap extends StatelessWidget {
  const LessonMap({super.key, this.onLesson, this.onHelp});
  final ValueChanged<String>? onLesson;
  final VoidCallback? onHelp;

  static const width = 390.0;
  static const height = 371.0;
  /// Frame offset of the map art top within the screen.
  static const top = 475.0;

  /// Circle offsets: frame node ids 660:1637 (1), 660:1638 (2), 660:1639 (3),
  /// 660:1635 (4, 193) and 660:1640 (5, 68).
  static const activeLeft = 171.0, activeTop = 71.0;
  static const headingTop = 74.0;
  static const lesson1Left = -8.0, lesson1Top = 279.0;
  static const lesson2Left = 25.0, lesson2Top = 200.0;
  static const lesson3Left = 100.0, lesson3Top = 171.0;
  static const lockedLeft = 330.0, lockedTop = 35.0;
  static const helpLeft = 174.0, helpTop = 290.0;

  /// Circle centres and states, in route order.
  static const stops = <RouteStop>[
    RouteStop(center: Offset(lesson1Left + 34, lesson1Top + 34),
        kind: LessonKind.completed),
    RouteStop(center: Offset(lesson2Left + 34, lesson2Top + 34),
        kind: LessonKind.completed),
    RouteStop(center: Offset(lesson3Left + 34, lesson3Top + 34),
        kind: LessonKind.completed),
    RouteStop(center: Offset(activeLeft + 96.5, activeTop + 96.5),
        kind: LessonKind.active, radius: 96.5),
    RouteStop(center: Offset(lockedLeft + 34, lockedTop + 34),
        kind: LessonKind.locked),
  ];

  @override
  Widget build(BuildContext context) => LessonMapBody(
    stops: stops, onLesson: onLesson, onHelp: onHelp);
}

/// Stateful part: the route's drag state lives here so a swipe anywhere on the
/// map moves the road, while the lesson circles keep their own taps.
class LessonMapBody extends StatefulWidget {
  const LessonMapBody({super.key, required this.stops, this.onLesson, this.onHelp});
  final List<RouteStop> stops;
  final ValueChanged<String>? onLesson;
  final VoidCallback? onHelp;

  /// How far the sheet follows the finger before it starts resisting.
  static const panLimit = 40.0;
  /// Hard stop of the rubber band.
  static const panMax = 64.0;

  @override
  State<LessonMapBody> createState() => _LessonMapBodyState();
}

class _LessonMapBodyState extends State<LessonMapBody>
    with SingleTickerProviderStateMixin {
  final GlobalKey<LessonRouteState> _routeKey = GlobalKey<LessonRouteState>();
  double _originX = 0;
  bool _moving = false;

  /// The map is one sheet: a drag moves the road, the circles, the heading and
  /// the help button together, then the sheet eases back to the frame layout.
  double _raw = 0;
  double _pan = 0;
  double _panAtRelease = 0;
  late final AnimationController _settle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));

  /// How far the sheet follows the finger before it starts resisting.
  static const panLimit = LessonMapBody.panLimit;
  /// Hard stop of the rubber band.
  static const panMax = LessonMapBody.panMax;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() {
      setState(() => _pan = _panAtRelease * (1 - _settle.value));
    });
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent event) {
    _originX = event.position.dx;
    _moving = false;
    _settle.stop();
    // A new touch continues from where the sheet currently stands.
    _raw = _pan;
  }

  void _move(PointerMoveEvent event) {
    if (!_moving && (event.position.dx - _originX).abs() < 6) return;
    _moving = true;
    _routeKey.currentState?.beginDrag();
    _routeKey.currentState?.dragBy(event.delta.dx);
    setState(() {
      _raw += event.delta.dx;
      _pan = _rubber(_raw);
    });
  }

  /// Follows the finger up to [panLimit], then gives only a third of the rest.
  static double _rubber(double raw) {
    final sign = raw.isNegative ? -1.0 : 1.0;
    final distance = raw.abs();
    if (distance <= panLimit) return raw;
    final eased = panLimit + (distance - panLimit) / 3;
    return sign * math.min(eased, panMax);
  }

  void _end([PointerEvent? _]) {
    if (_moving) _routeKey.currentState?.endDrag();
    _moving = false;
    if (_pan == 0) return;
    _panAtRelease = _pan;
    _settle
      ..value = 0
      ..animateTo(1, curve: Curves.easeOutCubic).whenCompleteOrCancel(() {
        if (mounted) setState(() => _pan = 0);
      });
    _raw = 0;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: LessonMap.width, height: LessonMap.height,
    // A Listener, not a drag recognizer: a swipe anywhere on the map moves the
    // road, while the lesson circles keep their own taps.
    child: Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _end,
      onPointerCancel: _end,
      child: ClipRect(child: Transform.translate(
        key: const Key('lesson-map-sheet'),
        offset: Offset(_pan, 0),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned.fill(child: LessonRoute(key: _routeKey, stops: widget.stops)),
        const Positioned(left: 22, top: LessonMap.headingTop,
          child: AppText('Занятия', variant: AppTextVariant.h2,
              textAlign: TextAlign.center)),
        Positioned(left: LessonMap.lesson3Left, top: LessonMap.lesson3Top,
          child: LessonNode(kind: LessonKind.completed, number: '3',
              onTap: () => widget.onLesson?.call('3'))),
        Positioned(left: LessonMap.lesson2Left, top: LessonMap.lesson2Top,
          child: LessonNode(kind: LessonKind.completed, number: '2',
              onTap: () => widget.onLesson?.call('2'))),
        Positioned(left: LessonMap.lesson1Left, top: LessonMap.lesson1Top,
          child: LessonNode(kind: LessonKind.completed, number: '1',
              onTap: () => widget.onLesson?.call('1'))),
        Positioned(left: LessonMap.activeLeft, top: LessonMap.activeTop,
          child: LessonNode(kind: LessonKind.active, number: '4',
              onTap: () => widget.onLesson?.call('4'))),
        Positioned(left: LessonMap.helpLeft, top: LessonMap.helpTop,
          child: HelpButton(onTap: widget.onHelp)),
        // Locked lesson: frame 660:1640 circle at 330/510 (map-local 330/35).
        Positioned(left: LessonMap.lockedLeft, top: LessonMap.lockedTop,
          child: LessonNode(kind: LessonKind.locked, number: '5',
              label: 'Это занятие откроется через Х дней',
              onTap: () => widget.onLesson?.call('5'))),
      ]))),
    ),
  );
}
