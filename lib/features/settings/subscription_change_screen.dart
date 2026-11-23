// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/plan_card.dart';
import '../../design_system/molecules/settings_header.dart';

/// Final Figma frame 604:1740, 390 x 844; the third card starts below the fold.
class SubscriptionChangeScreen extends StatelessWidget {
  const SubscriptionChangeScreen({super.key, this.onPlanSelected, this.onBack});
  final ValueChanged<String>? onPlanSelected;
  final VoidCallback? onBack;

  /// Frame 604:1740: feature lines are 63/185/112/120 wide.
  static const widths = [63.0, 185.0, 112.0, 120.0];

  static const plans = <List<Object>>[
    ['Шаг за шагом', '27 BYN', '750 ₽',
      ['30 дней', '12  занятий', '4 творческих занятия', 'Обмен баллов на подарки']],
    ['Движение вперед', '53 BYN', '1450 ₽',
      ['30 дней', '22 занятия', '8 творческих занятия', 'Обмен баллов на подарки']],
    ['Новый старт', '27 BYN', '750 ₽',
      ['30 дней', '12 занятий', '4 творческих занятия', 'Обмен баллов на подарки']],
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('subscription-change-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: Stack(children: [
        SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.ml, top: 114),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < plans.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              PlanCard(
                title: plans[i][0] as String,
                price: plans[i][1] as String,
                priceRub: plans[i][2] as String,
                features: (plans[i][3] as List).cast<String>(),
                featureWidths: widths,
                onTap: () => onPlanSelected?.call(plans[i][0] as String),
              ),
            ],
          ]),
        )),
        // Frame 604:1740 has the settings header above the cards.
        Positioned(left: AppSpacing.sm, top: 30,
          child: SettingsHeader(onTap: onBack,
              buttonKey: const Key('subscription-change-back'))),
      ]),
    ),
  );
}
