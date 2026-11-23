// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';
import '../assets/app_assets.dart';

/// "Помощь" button with the exported paper-plane icon.
///
/// Frame 660:1549: 195x57, radius 16, primary fill, 32/16 padding, icon 40.
class HelpButton extends StatelessWidget {
  const HelpButton({super.key, this.onTap});
  final VoidCallback? onTap;

  static const width = 195.0;
  static const height = 57.0;
  static const iconSize = 40.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width, height: height,
        decoration: BoxDecoration(
          color: FigmaTokens.colorButtonBgDefault,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
          boxShadow: AppShadows.control,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Flexible(child: AppText('Помощь', variant: AppTextVariant.label,
              tone: AppTextTone.inverse, maxLines: 1,
              overflow: TextOverflow.ellipsis)),
          SvgPicture.asset(AppAssets.paperPlane,
            width: iconSize, height: iconSize,
            colorFilter: const ColorFilter.mode(
                FigmaTokens.colorButtonText, BlendMode.srcIn)),
        ]),
      ),
    ),
  );
}
