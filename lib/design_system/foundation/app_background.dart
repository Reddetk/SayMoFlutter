// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';

/// The app background of the content screens: a vertical gradient that starts
/// solid and reaches `surface` at the bottom (stops 0.471 → 1).
///
/// It fills the viewport even when the content is shorter. The screens used to
/// paint the gradient on a bare `DecoratedBox` inside a scroll view, so on short
/// screens (Security, for instance) the gradient stopped at the content and the
/// flat scaffold colour showed below — a visible seam.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints.expand(),
    decoration: const BoxDecoration(gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
      stops: [0.471, 1],
    )),
    // The gradient fills the viewport, but the width is passed loosely: the
    // screens size their content columns (366 and friends) themselves, and a
    // tight width here would stretch those columns by 12 px and shift every
    // inner element.
    child: Align(alignment: Alignment.topLeft, widthFactor: 1, child: child),
  );
}
