// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// Settings input group: an accent card with a label and a white field.
///
/// Frame 509:2937 (`Input/Settings`): 304x139, radius 4, padding 16, 24 between
/// the label (24/32) and the 272x51 white field (radius 16, padding 16/32).
class SettingsInputCard extends StatelessWidget {
  const SettingsInputCard({super.key, required this.label, this.value, this.width = 304,
      this.fieldHeight = 51, this.controller, this.onChanged});
  final String label;
  /// Frame width: 304 on the view screen, 300 on the edit and program screens.
  final double width;
  /// 51 on 509:2937, 54 on 509:3052; the card is 88 + fieldHeight high.
  final double fieldHeight;
  final String? value;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  static const defaultWidth = 304.0;
  static const fieldWidth = 272.0;

  @override
  Widget build(BuildContext context) => Container(
    width: width, height: 88 + fieldHeight,
    decoration: BoxDecoration(
      color: FigmaTokens.colorBackgroundAccent,
      borderRadius: BorderRadius.circular(FigmaTokens.radiusSm),
    ),
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppText(label, variant: AppTextVariant.h3,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
      const SizedBox(height: AppSpacing.lg),
      SizedBox(width: fieldWidth, height: fieldHeight, key: const Key('settings-input-field'), child: DecoratedBox(
        decoration: BoxDecoration(
          color: FigmaTokens.colorBackgroundSurfaceRaised,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl, vertical: AppSpacing.md),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppTypography.inter,
              fontSize: FigmaTokens.fontSizeBody,
              fontWeight: AppTypography.medium,
              color: FigmaTokens.colorTextPrimary,
            ),
            decoration: InputDecoration.collapsed(
              hintText: value,
              border: InputBorder.none,
            ),
          ),
        ),
      )),
    ]),
  );
}
