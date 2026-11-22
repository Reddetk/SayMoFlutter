// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../typography/app_text.dart';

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

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Characters exactly as exported: "SAY   MO." keeps the wide gap.
      // One line, as in the frames: the wordmark never wraps.
      const AppText('SAY   MO.', variant: AppTextVariant.h1,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible,
          boxHeight: wordmarkBoxHeight),
      const SizedBox(height: AppSpacing.xxxl),
      AppText(title, variant: AppTextVariant.h2, textAlign: TextAlign.center,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible,
          boxHeight: titleBoxHeight),
    ],
  );
}
