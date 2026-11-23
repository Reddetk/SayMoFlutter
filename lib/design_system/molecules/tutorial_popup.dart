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
/// chevrons at 20/58 and 315/58 walk through the hints.
class TutorialPopup extends StatelessWidget {
  const TutorialPopup({super.key, required this.text, this.onPrev, this.onNext});
  final String text;
  final VoidCallback? onPrev, onNext;

  /// Frame 485:6974 exports this text; kept here so the preview and the screen
  /// share one source.
  static const defaultText = 'Когда выполните задание, сфотографируйте его, '
      'нажмите на значок скрепки и отправьте фото ответа';

  static const width = 377.0;
  static const height = 160.0;

  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    decoration: BoxDecoration(
      color: FigmaTokens.colorButtonInverseBgDefault,
      borderRadius: BorderRadius.circular(FigmaTokens.radiusLg),
    ),
    child: Stack(children: [
      Positioned(left: 78, top: 32, child: SizedBox(width: 221,
        child: AppText(text, variant: AppTextVariant.body, maxLines: 4))),
      Positioned(left: 20, top: 58, child: _Chevron(
        key: const Key('popup-prev'), onTap: onPrev)),
      Positioned(left: 315, top: 58, child: _Chevron(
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
      child: SizedBox(width: 42, height: 44, child: Center(
        child: Transform.rotate(angle: flipped ? math.pi : 0,
          child: const AppIcon(AppIconKind.chevronLeft)))),
    ),
  );
}
