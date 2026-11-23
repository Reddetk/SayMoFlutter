// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/foundation/app_background.dart';
import '../../design_system/molecules/plan_card.dart';
import '../../design_system/molecules/settings_header.dart';
import 'subscription_plans.dart';

/// `Settings / Subscription / Subscription Change` of frame 604:1740.
///
/// The same three cards at 20/114 and the exported 144x80 two-line
/// "Выбрать\nтариф" action at 236/730. A tap selects a card (2 px green
/// border); the action then leads to the upgrade or downgrade notice.
class SubscriptionChangeScreen extends StatefulWidget {
  const SubscriptionChangeScreen({super.key, this.onBack, this.onConfirm});
  final VoidCallback? onBack;
  /// Called with the chosen plan title.
  final ValueChanged<String>? onConfirm;

  static const confirmLabel = 'Выбрать\nтариф';

  @override
  State<SubscriptionChangeScreen> createState() =>
      _SubscriptionChangeScreenState();
}

class _SubscriptionChangeScreenState extends State<SubscriptionChangeScreen> {
  /// No card is preselected: the frame shows every card in its 1 px state.
  int? _selected;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(key: const Key('subscription-change-background'),
      child: Stack(children: [
        SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.ml, top: 114,
              bottom: 160),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < subscriptionPlans.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              PlanCard(
                title: subscriptionPlans[i].title,
                price: subscriptionPlans[i].price,
                priceRub: subscriptionPlans[i].priceRub,
                trial: subscriptionPlans[i].trial,
                features: subscriptionPlans[i].features,
                selected: !subscriptionPlans[i].trial && i == _selected,
                onTap: subscriptionPlans[i].trial ? null
                    : () => setState(() => _selected = i),
              ),
            ],
          ]),
        )),
        Positioned(left: 12, top: 30, child: SettingsHeader(
            onTap: widget.onBack,
            buttonKey: const Key('subscription-change-back'))),
        Positioned(left: 236, top: 730, child: SizedBox(
          width: 144, height: 80,
          child: AppButton(
            label: SubscriptionChangeScreen.confirmLabel,
            fullWidth: true, maxLines: 2,
            onPressed: () {
              final plan = _selected;
              if (plan != null) {
                widget.onConfirm?.call(subscriptionPlans[plan].title);
              }
            },
          ),
        )),
      ])),
  );
}
