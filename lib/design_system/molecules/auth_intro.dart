// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../typography/app_text.dart';

/// Auth header: the SayMo wordmark above the screen title.
///
/// Frame 227:1974 puts the wordmark (Onest Bold 64/72) 64 px above the title.
/// The exported wordmark carries a vector `Exclude` mark (node 446:5597) that is
/// not in `assets/icons` yet, so this molecule renders the characters only.
class AuthIntro extends StatelessWidget {
  const AuthIntro({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Characters exactly as exported: "SAY   MO." keeps the wide gap.
      // One line, as in the frame: the wordmark never wraps to a second line.
      const AppText('SAY   MO.', variant: AppTextVariant.h1,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
      const SizedBox(height: AppSpacing.xxxl),
      // One line, as in the frames: the title box (302) is wider than the
      // content column (296), so wrapping would break the exported rhythm.
      AppText(title, variant: AppTextVariant.h2, textAlign: TextAlign.center,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
    ],
  );
}
