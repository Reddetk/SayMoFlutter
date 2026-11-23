// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:math' as math;
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../icons/app_icon.dart';
import '../typography/app_text.dart';

/// Coach-mark popup of the trial lesson (frame 485:6999, `Popup/Tutorial`).
///
/// 377x160, radius 20, white; the text sits at 78/32 inside it and two 42x44
/// chevrons at 20/58 and 315/58 walk through the hints. Frame 485:6878 hides
/// the left chevron (`visible: false`), so a step can carry a single arrow.
class TutorialPopup extends StatelessWidget {
  const TutorialPopup({super.key, required this.text, this.onPrev, this.onNext,
      this.width = 377, this.height = 160, this.textLeft = 78,
      this.textTop = 32, this.textWidth = 221, this.prevLeft = 20,
      this.nextLeft = 315, this.buttonTop = 58, this.nextTop,
      this.showPrev = true});
  final String text;
  final VoidCallback? onPrev, onNext;
  /// False on the first step of the chain, where the frame hides the arrow.
  final bool showPrev;

  /// Exported per usage: 377x160 on 485:6999, 319x136 on 485:6878.
  final double width, height, textLeft, textTop, textWidth, prevLeft,
      nextLeft, buttonTop;
  /// Frame 485:6878 puts the next chevron 12 px higher than the previous one.
  final double? nextTop;

  /// Frame 485:6974 exports this text; kept here so the preview and the screen
  /// share one source.
  static const defaultText = 'Когда выполните задание, сфотографируйте его, '
      'нажмите на значок скрепки и отправьте фото ответа';


  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    decoration: BoxDecoration(
      color: FigmaTokens.colorButtonInverseBgDefault,
      borderRadius: BorderRadius.circular(FigmaTokens.radiusLg),
    ),
    child: Stack(children: [
      Positioned(left: textLeft, top: textTop, child: SizedBox(width: textWidth,
        child: AppText(text, variant: AppTextVariant.body, maxLines: 4))),
      if (showPrev) Positioned(left: prevLeft, top: buttonTop, child: _Chevron(
        key: const Key('popup-prev'), onTap: onPrev)),
      Positioned(left: nextLeft, top: nextTop ?? buttonTop, child: _Chevron(
        key: const Key('popup-next'), onTap: onNext, flipped: true)),
    ]),
  );
}

class _Chevron extends StatelessWidget {
  const _Chevron({super.key, this.onTap, this.flipped = false});
  final VoidCallback? onTap;
  final bool flipped;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(width: 44, height: 44, child: Align(
        alignment: flipped ? Alignment.centerRight : Alignment.centerLeft,
        child: Transform.rotate(angle: flipped ? math.pi : 0,
          child: const AppIcon(AppIconKind.chevronLeft)))),
    ),
  );
}
