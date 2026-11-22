// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:math' as math;
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../icons/app_icon.dart';
import '../typography/app_text.dart';

/// Dark-green call-to-action banner with a right chevron.
///
/// Frame 660:1549: 339x80, radius 16, padding 32/16/8/16, 20 between the text
/// and the arrow.
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text, this.onTap});
  final String text;
  final VoidCallback? onTap;

  static const width = 339.0;
  static const minHeight = 80.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        // Frame 660:1549 fixes the banner at 80: two 24 px lines + 16/16.
        height: minHeight,
        decoration: BoxDecoration(
          color: FigmaTokens.colorButtonBgDefault,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
        ),
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
        child: Row(children: [
          Expanded(child: AppText(text, variant: AppTextVariant.label,
              tone: AppTextTone.inverse, maxLines: 2,
              overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 20),
          // Frame: the arrow instance is 29 wide holding the 42-wide icon frame
          // with a 12-wide glyph, so the glyph itself keeps its size.
          SizedBox(width: 29, height: 44, child: OverflowBox(
            minWidth: 42, maxWidth: 42, minHeight: 44, maxHeight: 44,
            // The frame uses Linear/Chevron-left rotated to point right.
            child: Transform.rotate(angle: math.pi,
                child: const AppIcon(AppIconKind.chevronLeft, tone: AppIconTone.inverse)),
          )),
        ]),
      ),
    ),
  );
}
