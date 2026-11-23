// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/foundation/app_background.dart';
import '../../design_system/molecules/plan_card.dart';
import '../../design_system/molecules/settings_header.dart';
import 'subscription_plans.dart';

/// `Subscription / Choise` of frame 268:3725, 390 x 844.
///
/// Three 350x330 cards at 20/114 with 24 px between them and the 180x56
/// "Подключить" action pinned at 205/755. The third card is the used trial.
class SubscriptionChoiseScreen extends StatefulWidget {
  const SubscriptionChoiseScreen({super.key, this.onBack, this.onConnect});
  final VoidCallback? onBack;
  /// Called with the selected plan title.
  final ValueChanged<String>? onConnect;

  static const connectLabel = 'Подключить';

  @override
  State<SubscriptionChoiseScreen> createState() =>
      _SubscriptionChoiseScreenState();
}

class _SubscriptionChoiseScreenState extends State<SubscriptionChoiseScreen> {
  /// No card is preselected: the frame shows every card in its 1 px state.
  int? _selected;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(key: const Key('subscription-choise-background'),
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
            buttonKey: const Key('subscription-choise-back'))),
        Positioned(left: 205, top: 755, child: SizedBox(
          width: 180, height: AppControlSize.buttonHeight,
          child: AppButton(
            label: SubscriptionChoiseScreen.connectLabel,
            fullWidth: true,
            onPressed: () {
              final plan = _selected;
              if (plan != null) {
                widget.onConnect?.call(subscriptionPlans[plan].title);
              }
            },
          ),
        )),
      ])),
  );
}
