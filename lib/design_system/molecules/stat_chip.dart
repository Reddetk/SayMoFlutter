// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// Small surface box with a 16/24 caption, used for the lesson counters.
///
/// Frame 660:1549: radius 14, padding 10, surface fill; the text wraps to two
/// lines inside the 117-wide box.
class StatChip extends StatelessWidget {
  const StatChip({super.key, required this.label, this.width});
  final String label;

  /// Exported chip width (137 and 103 in frame 660:1549); null hugs the caption.
  final double? width;

  static const radius = 14.0;
  static const padding = 10.0;
  /// Exported chip box: text 117 wide, padding 10 on each side.
  static const captionWidth = 137.0;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    constraints: const BoxConstraints(maxWidth: captionWidth),
    decoration: BoxDecoration(
      color: FigmaTokens.colorBackgroundSurface,
      borderRadius: BorderRadius.circular(radius),
    ),
    padding: const EdgeInsets.all(padding),
    child: AppText(label, variant: AppTextVariant.body, textAlign: TextAlign.start),
  );
}
