import 'dart:math' as math;
import 'dart:ui' show PathMetric;

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';

import '../../core/theme/figma_tokens.dart';
import '../foundation/app_motion.dart';
import 'home_map_route.dart';
import 'lesson_node.dart';

/// One stop of the route: where the circle is and what state it has.
class RouteStop {
  const RouteStop({required this.center, required this.kind, this.radius = 34});
  final Offset center;
  final LessonKind kind;
  final double radius;
}

/// The dashed route of the lesson map, alive under the finger.
///
/// The static frame draws a dashed curve. The exported SVG is that dashed line
/// itself, so the dashes cannot be offset; the molecule rebuilds the centre
/// line from the dash midpoints and paints its own dashes. Dragging along the
/// map advances the dash phase and walks a soft light along the curve; at rest
/// the light waits at the active lesson and the dashes drift slowly, so the
/// route reads as a road rather than a painted decoration.
///
/// The light takes the colour of the lesson it is closest to: green for a
/// finished one, the violet of the active one, grey for a locked one.
class LessonRoute extends StatefulWidget {
  const LessonRoute({super.key, required this.stops, this.height = 372});
  final List<RouteStop> stops;
  final double height;

  /// Dash and gap of the exported line, in map pixels.
  static const dash = 11.0;
  static const gap = 7.0;
  static const strokeWidth = 4.0;

  /// How far the pattern travels during one idle cycle (30 s).
  static const idleDrift = 90.0;

  @override
  State<LessonRoute> createState() => LessonRouteState();
}

class LessonRouteState extends State<LessonRoute>
    with SingleTickerProviderStateMixin {
  late final Path _path = _buildPath();
  late final PathMetric _metric = _path.computeMetrics().first;
  late final AnimationController _idle = AnimationController(
      vsync: this, duration: const Duration(seconds: 30));

  /// Phase accumulated by dragging, on top of the idle drift.
  double dragPhase = 0;
  /// Position of the light along the route, 0..1.
  double progress = 0;
  bool dragging = false;
  bool _reduceMotion = false;

  double get phase =>
      dragPhase + (dragging || _reduceMotion ? 0 : _idle.value * LessonRoute.idleDrift);

  @override
  void initState() {
    super.initState();
    progress = _initialProgress();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = !AppMotion.enabled(context);
    if (_reduceMotion) {
      _idle.stop();
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  Path _buildPath() {
    // Quadratic smoothing through the dash midpoints: the same curve, without
    // the facets a polyline would show at this sampling rate.
    const points = homeRoute;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length - 1; i++) {
      final control = points[i];
      final end = Offset(
          (points[i].dx + points[i + 1].dx) / 2,
          (points[i].dy + points[i + 1].dy) / 2);
      path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    return path;
  }

  /// The light rests at the point of the route just outside the active circle:
  /// the closest point is under the opaque circle and would be invisible.
  double _initialProgress() {
    Offset? active;
    double radius = 0;
    for (final stop in widget.stops) {
      if (stop.kind == LessonKind.active) {
        active = stop.center;
        radius = stop.radius;
      }
    }
    if (active == null) return 0.4;
    var best = 0.0;
    var bestDistance = double.infinity;
    for (var i = 0; i <= 240; i++) {
      final t = i / 240;
      final tangent = _metric.getTangentForOffset(t * _metric.length);
      if (tangent == null) continue;
      final distance = (tangent.position - active).distance;
      if (distance < radius + 8) continue;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = t;
      }
    }
    return bestDistance == double.infinity ? 0.4 : best;
  }

  Color _lightColor(Offset at) {
    // The light belongs to the active lesson when it stands on its edge, even
    // though the edge of a neighbouring small circle can be a few pixels closer.
    for (final stop in widget.stops) {
      if (stop.kind == LessonKind.active &&
          (stop.center - at).distance - stop.radius <= 12) {
        return FigmaTokens.colorStateLockedHover;
      }
    }
    // Otherwise it takes the colour of the circle edge it is closest to.
    var best = widget.stops.first;
    var bestDistance = double.infinity;
    for (final stop in widget.stops) {
      final distance = (stop.center - at).distance - stop.radius;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = stop;
      }
    }
    return switch (best.kind) {
      LessonKind.active => FigmaTokens.colorStateLockedHover,
      LessonKind.completed => FigmaTokens.colorButtonBgDefault,
      LessonKind.locked => FigmaTokens.colorStateLocked,
    };
  }

  /// Called by the map's pointer listener: a drag anywhere on the map moves
  /// the road, including over a lesson circle. The circle tap still works
  /// because a [Listener] does not join the gesture arena.
  void beginDrag() {
    setState(() => dragging = true);
  }

  void dragBy(double dx) {
    setState(() {
      dragging = true;
      dragPhase = (dragPhase - dx) % (LessonRoute.dash + LessonRoute.gap);
      progress = (progress + dx / _metric.length).clamp(0.0, 1.0);
    });
  }

  void endDrag() {
    if (dragging) setState(() => dragging = false);
  }

  @override
  Widget build(BuildContext context) {
    final tangent = _metric.getTangentForOffset(progress * _metric.length);
    final at = tangent?.position ?? Offset.zero;
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _idle,
          builder: (context, _) => CustomPaint(
            key: const Key('lesson-route'),
            size: Size.infinite,
            painter: _RoutePainter(
              metric: _metric,
              phase: phase,
              light: at,
              lightColor: _lightColor(at),
              dragging: dragging,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.metric, required this.phase,
      required this.light, required this.lightColor, required this.dragging});
  final PathMetric metric;
  final double phase;
  final Offset light;
  final Color lightColor;
  final bool dragging;

  static final _dashPaint = Paint()
    ..color = FigmaTokens.colorTextPrimary
    ..strokeWidth = LessonRoute.strokeWidth
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    const period = LessonRoute.dash + LessonRoute.gap;
    final total = metric.length;
    final start = phase % period;
    for (var d = -start; d < total; d += period) {
      final from = math.max(0.0, d);
      final to = math.min(total, d + LessonRoute.dash);
      if (to > from) canvas.drawPath(metric.extractPath(from, to), _dashPaint);
    }

    // Soft light: a wide halo plus a small core. It brightens while dragging.
    final strength = dragging ? 0.38 : 0.28;
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          lightColor.withValues(alpha: strength),
          lightColor.withValues(alpha: strength * 0.30),
          lightColor.withValues(alpha: 0),
        ],
        stops: const [0, 0.42, 1],
      ).createShader(Rect.fromCircle(center: light, radius: 44));
    canvas.drawCircle(light, 44, halo);
    // A bead of light, legible on the white card and on the coloured circles:
    // white centre with a thin ring of the lesson colour.
    canvas.drawCircle(light, 8, Paint()..color = FigmaTokens.colorTextInverse);
    canvas.drawCircle(light, 8, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = lightColor);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) =>
      old.phase != phase || old.light != light || old.dragging != dragging ||
      old.lightColor != lightColor;
}
