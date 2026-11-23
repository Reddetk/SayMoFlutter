// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../assets/app_assets.dart';
import '../typography/app_text.dart';

/// The four entries of the settings list, so a screen never names an asset file.
enum SettingsIcon { personal, program, security, subscription }

/// One settings entry: a white 285x82 card with a 50x50 icon and an 18/24 label.
///
/// Frame 268:3146 (`Button/Settings`): radius 16, padding 16/32, 20 between the
/// icon and the text.
class SettingsRow extends StatelessWidget {
  const SettingsRow({super.key, required this.icon, required this.label,
      this.onTap});
  final SettingsIcon icon;
  final String label;
  final VoidCallback? onTap;

  static String assetFor(SettingsIcon icon) => switch (icon) {
    SettingsIcon.personal => AppAssets.settingsPersonal,
    SettingsIcon.program => AppAssets.settingsProgram,
    SettingsIcon.security => AppAssets.settingsSecurity,
    SettingsIcon.subscription => AppAssets.settingsSubscription,
  };

  static const width = 285.0;
  static const height = 82.0;
  static const iconSize = 50.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width, height: height,
        decoration: BoxDecoration(
          color: FigmaTokens.colorButtonInverseBgDefault,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
        ),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        child: Row(children: [
          SvgPicture.asset(assetFor(icon), width: iconSize, height: iconSize,
            colorFilter: const ColorFilter.mode(
                FigmaTokens.colorButtonInverseText, BlendMode.srcIn)),
          const SizedBox(width: AppSpacing.ml),
          // Frame text is 153 wide in a 151 content box: it overflows by 2 px
          // rather than being ellipsized.
          Expanded(child: AppText(label, variant: AppTextVariant.label,
              maxLines: 1, softWrap: false, overflow: TextOverflow.visible)),
        ]),
      ),
    ),
  );
}
