// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// A subscription plan card of frame 604:1740.
///
/// 350x330: title at 64/22, price at 226/97, the rouble price at 246/137 and a
/// feature list from 96/93. Offsets are absolute because the exported text
/// boxes do not line up in a flow.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.title, required this.price,
      required this.priceRub, required this.features, this.featureWidths, this.onTap});
  final String title, price, priceRub;
  final List<String> features;
  /// Exported width per feature (63/185/112/120); null keeps one column.
  final List<double>? featureWidths;
  final VoidCallback? onTap;

  static const width = 350.0;
  static const height = 330.0;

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
          borderRadius: BorderRadius.circular(FigmaTokens.radiusLg),
        ),
        child: Stack(children: [
          Positioned(left: 64, top: 22, child: AppText(title,
              variant: AppTextVariant.h2, maxLines: 1, softWrap: false)),
          Positioned(left: 226, top: 97, child: AppText(price,
              variant: AppTextVariant.h3)),
          Positioned(left: 246, top: 137, child: AppText(priceRub,
              variant: AppTextVariant.body)),
          Positioned(left: 96, top: 93, child: SizedBox(width: 200,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < features.length; i++) Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: SizedBox(
                  width: featureWidths != null && i < featureWidths!.length
                      ? featureWidths![i] : null,
                  child: AppText(features[i], variant: AppTextVariant.body))),
            ]))),
        ]),
      ),
    ),
  );
}
