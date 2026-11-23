// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// `Popup/Default` of frame 604:1619: 331x160, radius 20, white, text 283 wide
/// at 24/32 inside.
///
/// The tariff popups (473:6554, 604:3734, 604:3731) are the same component in
/// smaller sizes with a bold 24/32 title over a 16/24 line, so both the size and
/// the title are parameters.
class InfoPopup extends StatelessWidget {
  const InfoPopup({super.key, required this.text, this.title, this.onTap,
      this.width = InfoPopup.defaultWidth,
      this.height = InfoPopup.defaultHeight,
      this.textWidth = InfoPopup.defaultTextWidth});
  final String text;
  final String? title;
  final VoidCallback? onTap;
  final double width, height, textWidth;

  static const defaultWidth = 331.0;
  static const defaultHeight = 160.0;
  static const defaultTextWidth = 283.0;
  static const textLeft = 24.0;
  static const textTop = 32.0;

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
            child: title == null
                ? AppText(text, variant: AppTextVariant.body, maxLines: 4)
                : Column(crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min, children: [
                    // The tariff titles break where the frame breaks them (a
                    // literal newline in "Смена тарифа запланирована"), never
                    // because a wider fallback font ran out of room.
                    AppText(title!, variant: AppTextVariant.h3, maxLines: 2,
                        softWrap: false),
                    const SizedBox(height: AppSpacing.sm),
                    AppText(text, variant: AppTextVariant.body),
                  ]))),
        ]),
      ),
    ),
  );
}
