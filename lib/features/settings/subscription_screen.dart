// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../design_system/icons/app_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 519:3161, 390 x 844.
///
/// Containers are primary here: the two white cards are 366x141 and 366x158
/// with radius 0 and 32/24 padding, and their text boxes are derived from that,
/// because the exported text nodes and the container do not agree with each
/// other (see docs/plans/settings-subscription.md).
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key, this.onBack, this.onChangePlan,
      this.onPaymentHistory, this.onCancel});
  final VoidCallback? onBack, onChangePlan, onPaymentHistory, onCancel;

  static const title = 'Подписка';
  static const currentPlanLabel = 'Текущий тариф';
  static const planName = 'Шаг за шагом';
  static const priceByn = '27 BYN';
  static const priceRub = '750 ₽';
  static const nextPaymentLabel = 'Дата следующего \nсписания';
  static const nextPaymentDate = '01.05.2026';
  static const changePlan = 'Сменить тариф';
  static const paymentHistory = 'История платежей';
  static const cancel = 'Отменить подписку';

  static const _left = 12.0;
  static const _top = 30.0;
  static const _width = 366.0;
  static const _cardTop = 234.0;
  static const _card1Height = 141.0;
  static const _card2Top = 395.0;
  static const _card2Height = 158.0;
  static const _optionTop = 585.0;
  static const _optionGap = 24.0;
  static const _optionWidth = 270.0;
  static const _optionHeight = 54.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('subscription-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SingleChildScrollView(child: SizedBox(
        height: 844,
        child: Stack(children: [
          Positioned(left: _left, top: _top, child: SizedBox(width: _width,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: AppControlSize.headerHeight, child: Stack(children: [
              Positioned(left: 0, top: 0, child: Semantics(
                button: true, label: 'Назад',
                child: GestureDetector(
                  key: const Key('subscription-back'),
                  onTap: onBack,
                  behavior: HitTestBehavior.opaque,
                  child: Container(width: 64, height: 64,
                    decoration: const BoxDecoration(
                      color: FigmaTokens.colorButtonInverseBgDefault,
                      shape: BoxShape.circle),
                    child: const Center(child: AppIcon(AppIconKind.chevronLeft))),
                ),
              )),
              Positioned(left: 192, top: 12,
                child: SvgPicture.asset('assets/icons/logo_saymo_type.svg',
                  width: 174, height: 40,
                  colorFilter: const ColorFilter.mode(
                      FigmaTokens.colorTextPrimary, BlendMode.srcIn))),
            ])),
            const SizedBox(height: AppSpacing.xl),
            const SizedBox(width: _width, child: Center(child: AppText(title,
                variant: AppTextVariant.h2, textAlign: TextAlign.center,
                boxHeight: 44))),
          ]))),
          // Card 1: current plan. Absolute children, because the exported text
          // boxes do not follow the container padding.
          Positioned(left: _left, top: _cardTop, child: _Card(height: _card1Height,
            children: [
              // Frame 616:1337: 167x40 green pill at 169/69 inside the card.
      Positioned(left: 169, top: 69, child: Container(key: const Key('price-pill'),
        width: 167, height: 40,
        decoration: BoxDecoration(color: FigmaTokens.colorBrandSecondary,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusSm)))),
      const Positioned(left: 34, top: 27, child: AppText(currentPlanLabel,
                  variant: AppTextVariant.h3)),
              const Positioned(left: 34, top: 77, child: AppText(planName,
                  variant: AppTextVariant.body)),
              const Positioned(left: 193, top: 77, child: AppText(priceByn,
                  variant: AppTextVariant.label)),
              const Positioned(left: 267, top: 77, child: AppText(priceRub,
                  variant: AppTextVariant.body)),
            ])),
          // Card 2: next payment. Node 519:3203 has an empty fills list, so the
          // frame paints no bar over the date.
          const Positioned(left: _left, top: _card2Top, child: _Card(height: _card2Height,
            children: [
              Positioned(left: 34, top: 26, child: AppText(nextPaymentLabel,
                  variant: AppTextVariant.h3, maxLines: 2)),
              Positioned(left: 34, top: 109, child: AppText(nextPaymentDate,
                  variant: AppTextVariant.body)),
              // Node 519:3203 has an empty fills list: the frame paints no bar
              // over the date, so nothing is drawn here.
            ])),          Positioned(left: 60, top: _optionTop, child: Column(children: [
            _Option(label: changePlan, onTap: onChangePlan),
            const SizedBox(height: _optionGap),
            _Option(label: paymentHistory, onTap: onPaymentHistory),
            const SizedBox(height: _optionGap),
            _Option(label: cancel, onTap: onCancel),
          ])),
        ]),
      )),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.height, required this.children});
  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: SubscriptionScreen._width, height: height,
    color: FigmaTokens.colorButtonInverseBgDefault,
    child: Stack(clipBehavior: Clip.none, children: children),
  );
}
class _Option extends StatelessWidget {
  const _Option({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: SubscriptionScreen._optionWidth,
    height: SubscriptionScreen._optionHeight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: FigmaTokens.colorButtonInverseBgDefault,
        borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
      ),
      child: Material(color: Colors.transparent, child: InkWell(
        borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
        onTap: onTap,
        child: Center(child: AppText(label, variant: AppTextVariant.label)),
      )),
    ),
  );
}
