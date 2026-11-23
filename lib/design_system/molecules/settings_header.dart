// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../assets/app_assets.dart';
import '../icons/app_icon.dart';

/// Header of every settings screen: a 64 px white back circle on the left and
/// the 174x40 wordmark flush right, in a 64 px row.
///
/// The block used to be copied into ten screens (a Stack with two Positioned
/// children each), so any change had to be made ten times. Frame 268:3146:
/// wordmark at x=192 in the 366 column, top 12.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key, this.onTap, this.buttonKey, this.width = frameWidth});
  final VoidCallback? onTap;
  final Key? buttonKey;

  /// The settings content column.
  final double width;

  static const frameWidth = 366.0;
  static const height = 64.0;
  static const circle = 64.0;
  static const logoWidth = 174.0;
  static const logoHeight = 40.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: Row(children: [
      Semantics(
        button: true, label: 'Назад',
        child: GestureDetector(
          key: buttonKey,
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: circle, height: circle,
            decoration: const BoxDecoration(
              color: FigmaTokens.colorButtonInverseBgDefault,
              shape: BoxShape.circle),
            child: const Center(child: AppIcon(AppIconKind.chevronLeft)),
          ),
        ),
      ),
      const Spacer(),
      // The row centres the 40 px wordmark in the 64 px header (top 12).
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: SvgPicture.asset(AppAssets.wordmark,
          width: logoWidth, height: logoHeight,
          colorFilter: const ColorFilter.mode(
              FigmaTokens.colorTextPrimary, BlendMode.srcIn)),
      ),
    ]),
  );
}
