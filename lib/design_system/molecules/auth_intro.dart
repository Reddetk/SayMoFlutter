// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';
import '../assets/app_assets.dart';

/// Auth header: the SayMo wordmark above the screen title.
///
/// The exported boxes are part of the geometry: the wordmark box is 67 while
/// its h1 line is 72, and the title box differs per screen (31 on 227:1974,
/// 40 on 229:2624, 74 on 227:2064). Wrapping without these numbers shifts every
/// control below by up to 34 px.
///
/// The exported wordmark also carries a vector `Exclude` mark (node 446:5597)
/// that is not in `assets/icons` yet, so this molecule renders characters only.
class AuthIntro extends StatelessWidget {
  const AuthIntro({super.key, required this.title, this.titleBoxHeight});
  final String title;

  /// Exported title box height; null keeps the natural line box.
  final double? titleBoxHeight;

  /// Both auth frames give the wordmark a 67 px box.
  static const wordmarkBoxHeight = 67.0;

  /// Exported `Exclude` mark inside the 304x67 wordmark group (frame 227:1974).
  static const markWidth = 58.0;
  static const markHeight = 51.0;
  static const markLeft = 122.0;
  static const markTop = 9.0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // The exported wordmark is 304 wide while the sign-up column is 296:
      // Figma lets the group overflow by 4 px on each side, so the box is not
      // clamped by the column (OverflowBox keeps 304 and centres it).
      SizedBox(
        height: wordmarkBoxHeight,
        child: OverflowBox(
          minWidth: 304,
          maxWidth: 304,
          alignment: Alignment.center,
          child: SizedBox(
            key: const Key('auth-wordmark'),
            width: 304,
            height: wordmarkBoxHeight,
            child: Stack(clipBehavior: Clip.none, children: [
              // Characters exactly as exported: "SAY   MO." keeps the wide gap.
              // One line, as in the frames: the wordmark never wraps.
              const Align(
                alignment: Alignment.centerLeft,
                child: AppText('SAY   MO.', variant: AppTextVariant.h1,
                    maxLines: 1, softWrap: false, overflow: TextOverflow.visible,
                    boxHeight: wordmarkBoxHeight),
              ),
              // The export puts the bird mark over the characters, not next to.
              Positioned(left: markLeft, top: markTop,
                width: markWidth, height: markHeight,
                child: SvgPicture.asset(AppAssets.wordmarkMark,
                  width: markWidth, height: markHeight,
                  colorFilter: const ColorFilter.mode(
                      FigmaTokens.colorTextPrimary, BlendMode.srcIn)),
              ),
            ]),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.xxxl),
      AppText(title, variant: AppTextVariant.h2, textAlign: TextAlign.center,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible,
          boxHeight: titleBoxHeight),
    ],
  );
}
