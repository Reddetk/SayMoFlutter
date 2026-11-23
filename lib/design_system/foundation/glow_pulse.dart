// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'app_motion.dart';

/// A slow, weak halo behind one priority element of a screen.
///
/// Not a neon pulse: the light breathes once every [period] between
/// [minAlpha] and [maxAlpha], which is a few percent of opacity. It marks the
/// one thing the screen wants you to do (the active lesson, the primary action,
/// the current plan) without moving anything or changing the layout.
///
/// With the system "reduce motion" flag the halo stays at [minAlpha].
class GlowPulse extends StatefulWidget {
  const GlowPulse({super.key, required this.child, required this.color,
      this.borderRadius, this.period = const Duration(seconds: 4),
      this.minAlpha = 0.08, this.maxAlpha = 0.20,
      this.blurRadius = 22, this.spreadRadius = 4});
  final Widget child;
  final Color color;

  /// Null paints a circle glow (lesson nodes); a radius paints a rounded box.
  final BorderRadius? borderRadius;
  final Duration period;
  final double minAlpha, maxAlpha, blurRadius, spreadRadius;

  static const glowKey = Key('glow-pulse');

  @override
  State<GlowPulse> createState() => GlowPulseState();
}

class GlowPulseState extends State<GlowPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: widget.period);
  late final Animation<double> _breath =
      Tween<double>(begin: widget.minAlpha, end: widget.maxAlpha)
          .chain(CurveTween(curve: Curves.easeInOut))
          .animate(_controller);
  bool _reduceMotion = false;

  double get alpha => _reduceMotion ? widget.minAlpha : _breath.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = !AppMotion.enabled(context);
    if (_reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: IgnorePointer(child: DecoratedBox(
            key: GlowPulse.glowKey,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              color: Colors.transparent,
              boxShadow: [BoxShadow(
                color: widget.color.withValues(alpha: alpha),
                blurRadius: widget.blurRadius,
                spreadRadius: widget.spreadRadius,
              )],
            ),
          )),
        ),
        child!,
      ],
    ),
    child: widget.child,
  );
}
