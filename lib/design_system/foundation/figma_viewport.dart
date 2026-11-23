// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';

/// Keeps a 390x844 design frame readable on narrower phones.
///
/// The frames are drawn on a fixed 390x844 artboard with absolute positions, so
/// re-flowing them by hand would break the 1:1 reproduction. Below 390 logical
/// pixels the frame is scaled down uniformly instead of being clipped, which is
/// what the app did before: at 320 the right column of `/home` and the plan
/// cards were cut off.
///
/// Above 390 nothing is scaled: the screens stretch their gradient and centre
/// their content themselves.
class FigmaViewport extends StatelessWidget {
  const FigmaViewport({super.key, required this.child});
  final Widget child;

  static const designWidth = 390.0;
  static const designHeight = 844.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = media.size.width;
    if (width >= designWidth) return child;

    final scale = width / designWidth;
    return ColoredBox(
      color: FigmaTokens.colorBackgroundPrimary,
      child: SingleChildScrollView(
        child: SizedBox(
          width: width,
          // The scaled frame: 844 at the design width, shorter below it.
          height: designHeight * scale,
          // FittedBox lays the child out at 390 and then scales it; a plain
          // Transform would get a 320-wide child and scale it a second time.
          child: FittedBox(
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            child: SizedBox(
              key: const Key('figma-frame'),
              width: designWidth,
              height: designHeight,
              // The frame keeps its own coordinate space, so screens that use
              // LayoutBuilder see the artboard, not the phone.
              child: MediaQuery(
                data: media.copyWith(
                  size: const Size(designWidth, designHeight),
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
