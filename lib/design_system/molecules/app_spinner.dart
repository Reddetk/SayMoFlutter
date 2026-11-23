// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:math' as math;
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';

/// Eight-ray spinner of the loading frames (component 645:1302, 104x104).
///
/// The component is eight 11x31 rays on a ring, one highlighted at a time; the
/// highlight walks around, which is what the export shows as a single frame.
/// The rays keep the exported 11:31 ratio and 36.5 px centre distance at any
/// size, so a scaled spinner stays the same shape.
class AppSpinner extends StatefulWidget {
  const AppSpinner({super.key, this.size = 104,
      this.segmentDuration = const Duration(milliseconds: 120),
      this.animate = true});
  final double size;
  final Duration segmentDuration;
  final bool animate;

  @override
  State<AppSpinner> createState() => AppSpinnerState();
}

class AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: widget.segmentDuration * 8)..repeat();

  /// Index of the highlighted ray, 0..7.
  int get active => (_controller.value * 8).floor() % 8;

  @override
  void initState() {
    super.initState();
    if (!widget.animate) _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.size, height: widget.size,
    child: AnimatedBuilder(animation: _controller, builder: (context, _) {
      final unit = widget.size / 104;
      return Stack(children: [
        for (var i = 0; i < 8; i++)
          Transform.rotate(
            angle: i * math.pi / 4,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 11 * unit, height: 31 * unit,
                child: DecoratedBox(decoration: BoxDecoration(
                  color: i == active
                      ? FigmaTokens.colorButtonBgDefault
                      : FigmaTokens.colorBackgroundPrimary,
                  borderRadius: BorderRadius.circular(2 * unit),
                )),
              ),
            ),
          ),
      ]);
    }),
  );
}
