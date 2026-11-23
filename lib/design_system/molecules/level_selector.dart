// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// Difficulty picker: an accent card with a label and three white options.
///
/// Frame 509:3084: 300x298, radius 20 (604:1221), padding 16, label 24/32,
/// options 270x54
/// with 24 between them. The frame has no selected variant, so none is drawn.
class LevelSelector extends StatelessWidget {
  const LevelSelector({super.key, required this.options, this.selected,
      this.onChanged, this.label = 'Уровень сложности:'});
  final List<String> options;
  final String? selected;
  final ValueChanged<String>? onChanged;
  final String label;

  static const width = 300.0;
  // Frame draws 270 in a 268 content box (a 2 px overflow in the file).
  static const optionWidth = 268.0;
  static const optionHeight = 54.0;
  static const optionGap = 24.0;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    decoration: BoxDecoration(
      color: FigmaTokens.colorBrandSecondary,
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min, children: [
      AppText(label, variant: AppTextVariant.h3,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
      const SizedBox(height: AppSpacing.lg),
      for (var i = 0; i < options.length; i++) ...[
        if (i > 0) const SizedBox(height: optionGap),
        SizedBox(width: optionWidth, height: optionHeight, child: InkWell(
          borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
          onTap: () => onChanged?.call(options[i]),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: FigmaTokens.colorButtonInverseBgDefault,
              borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
            ),
            child: Center(child: AppText(options[i],
                variant: AppTextVariant.label, tone: AppTextTone.primary)),
          ),
        )),
      ],
    ]),
  );
}
