// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../assets/app_assets.dart';
import '../typography/app_text.dart';

/// One line of a plan card: the icon, the text and its exported width.
///
/// The widths are not decorative: the frame wraps "4 творческих занятия" into
/// two lines because the text box is 112 wide, so the same width must reach the
/// widget for the same breaks.
class PlanFeature {
  const PlanFeature(this.text, {this.width, this.icon = PlanIcon.calendar,
      this.dimmed = false});
  final String text;
  final double? width;
  final PlanIcon icon;
  final bool dimmed;
}

enum PlanIcon { calendar, book, star, gift }

/// `Card/Subscription` of frames 268:3725 / 604:1740 / 300:4150, 350x330.
///
/// Border 1 px black (2 px brand green when selected, white fill), the title
/// centred at the top, four icon rows on a 60 px pitch and the green price
/// block at 201/83. The trial card replaces the price with an outlined badge.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.title, required this.features,
      this.price, this.priceRub, this.trial = false, this.selected = false,
      this.onTap});
  final String title;
  final List<PlanFeature> features;
  final String? price, priceRub;
  final bool trial, selected;
  final VoidCallback? onTap;

  static const width = 350.0;
  static const height = 330.0;
  static const trialBadge = 'Пробный тариф уже пройден';

  /// Exported row tops inside the card; icons are 44, labels start at 96.
  static const rowTops = [83.0, 143.0, 201.0, 263.0];
  static const iconLeft = 22.0;
  static const labelLeft = 96.0;
  static const priceBlockLeft = 201.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, selected: selected, onTap: onTap,
    child: GestureDetector(
      key: const Key('plan-card'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width, height: height,
        // The border is painted on its own layer: a Container would inset the
        // content by the stroke and move every exported offset by 1 px.
        child: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
            color: trial
                ? FigmaTokens.colorStateLocked
                : selected ? FigmaTokens.colorButtonInverseBgDefault : null,
            borderRadius: BorderRadius.circular(AppRadius.planCard),
            border: Border.all(
              color: selected
                  ? FigmaTokens.colorButtonBgDefault
                  : FigmaTokens.colorTextPrimary,
              width: selected ? 2 : 1,
            ),
          ))),
          Positioned(left: 0, right: 0, top: 22, child: AppText(title,
              variant: AppTextVariant.h2, textAlign: TextAlign.center,
              maxLines: 1, softWrap: false)),
          for (var i = 0; i < features.length && i < rowTops.length; i++)
            Positioned(left: iconLeft, top: rowTops[i], child: _row(features[i])),
          if (trial) const Positioned(left: 200, top: 83, child: _TrialBadge())
          else if (price != null) Positioned(left: priceBlockLeft, top: 83,
            child: _PriceBlock(price: price!, priceRub: priceRub ?? '')),
        ]),
      ),
    ),
  );

  static Widget _row(PlanFeature feature) => Opacity(
    opacity: feature.dimmed ? 0.5 : 1,
    child: SizedBox(
      width: 289, height: 44,
      // Absolute children: the label sits at x=74 inside the row and its box is
      // 10 px below the icon top, exactly as the exported text nodes. The row is
      // 44 high while a two-line label is 48, so the stack must not clip.
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(left: 0, top: 0, child: SizedBox(width: 44, height: 44,
          child: Center(child: _glyph(feature.icon)))),
        Positioned(left: 74, top: 10, child: SizedBox(width: feature.width,
          child: AppText(feature.text, variant: AppTextVariant.body))),
      ]),
    ),
  );

  static Widget _glyph(PlanIcon icon) => switch (icon) {
    // The star's own export is 39x37: it is drawn at its frame size.
    PlanIcon.star => SvgPicture.asset(AppAssets.star, width: 39, height: 37,
        colorFilter: const ColorFilter.mode(
            FigmaTokens.colorTextPrimary, BlendMode.srcIn)),
    PlanIcon.calendar => _svg(AppAssets.calendar),
    PlanIcon.book => _svg(AppAssets.book),
    PlanIcon.gift => _svg(AppAssets.gift),
  };

  static Widget _svg(String asset) => SvgPicture.asset(asset,
      width: 44, height: 44,
      colorFilter: const ColorFilter.mode(
          FigmaTokens.colorTextPrimary, BlendMode.srcIn));
}

/// 134x93 green block at 201/83: "27 BYN" 24 bold over "750 ₽" 16.
class _PriceBlock extends StatelessWidget {
  const _PriceBlock({required this.price, required this.priceRub});
  final String price, priceRub;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('plan-price-block'),
    width: 134, height: 93,
    decoration: BoxDecoration(
      color: FigmaTokens.colorGreen200,
      borderRadius: BorderRadius.circular(AppRadius.planCard),
    ),
    child: Stack(children: [
      Positioned(left: 25, top: 13, width: 84, child: AppText(price,
          variant: AppTextVariant.h3, textAlign: TextAlign.center,
          maxLines: 1, softWrap: false)),
      Positioned(left: 25, top: 55, width: 84, child: AppText(priceRub,
          variant: AppTextVariant.body, textAlign: TextAlign.center,
          maxLines: 1, softWrap: false)),
    ]),
  );
}

/// 141x93 outlined block of the trial card, 3 lines of 16/24.
class _TrialBadge extends StatelessWidget {
  const _TrialBadge();

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('plan-trial-badge'),
    width: 141, height: 93, alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.planCard),
      border: Border.all(color: FigmaTokens.colorTextPrimary),
    ),
    child: const SizedBox(width: 91, child: AppText(PlanCard.trialBadge,
        variant: AppTextVariant.body, textAlign: TextAlign.center)),  );
}
