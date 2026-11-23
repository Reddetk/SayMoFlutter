// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';

/// Eight-segment spinner of the loading frames (component 645:1302, 104x104).
///
/// The file draws four 11x31 bars on the axes and four 30x30 blocks on the
/// diagonals; one segment is highlighted at a time and the highlight walks the
/// ring, which is what the export shows as a single frame.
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

  /// Index of the highlighted segment, 0..7.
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
      Widget seg(int i, double left, double top, double w, double h) =>
          Positioned(left: left * unit, top: top * unit,
            width: w * unit, height: h * unit,
            child: DecoratedBox(decoration: BoxDecoration(
              color: i == active
                  ? FigmaTokens.colorButtonBgDefault
                  : FigmaTokens.colorBackgroundPrimary,
              borderRadius: BorderRadius.circular(2 * unit),
            )));
      return Stack(children: [
        seg(0, 46, 0, 11, 31),    // top
        seg(1, 63, 11, 30, 30),   // top-right
        seg(2, 73, 46, 31, 11),   // right
        seg(3, 63, 63, 30, 30),   // bottom-right
        seg(4, 46, 73, 11, 31),   // bottom
        seg(5, 11, 63, 30, 30),   // bottom-left
        seg(6, 0, 46, 31, 11),    // left
        seg(7, 11, 11, 30, 30),   // top-left
      ]);
    }),
  );
}
