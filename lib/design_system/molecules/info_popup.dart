// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// `Popup/Default` of frame 604:1619: 331x160, radius 20, white, text 283 wide
/// at 24/32 inside.
class InfoPopup extends StatelessWidget {
  const InfoPopup({super.key, required this.text, this.onTap});
  final String text;
  final VoidCallback? onTap;

  static const width = 331.0;
  static const height = 160.0;
  static const textLeft = 24.0;
  static const textTop = 32.0;
  static const textWidth = 283.0;

  @override
  Widget build(BuildContext context) => Semantics(
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width, height: height,
        decoration: BoxDecoration(
          color: FigmaTokens.colorButtonInverseBgDefault,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusLg),
        ),
        child: Stack(children: [
          Positioned(left: textLeft, top: textTop, child: SizedBox(width: textWidth,
            child: AppText(text, variant: AppTextVariant.body, maxLines: 4))),
        ]),
      ),
    ),
  );
}
