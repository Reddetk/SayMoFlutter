import 'dart:async';

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/foundation/app_background.dart';
import '../../design_system/molecules/info_popup.dart';
import '../../design_system/molecules/plan_card.dart';
import '../../design_system/molecules/settings_header.dart';
import 'subscription_plans.dart';

/// `Subscription / Completed` of frame 300:4150, 390 x 844.
///
/// The chooser cards at 21/114, the dark "Подключить" at 205/755 and, after the
/// frame's 1.5 s timeout, the "Тариф активирован!" popup that leads home.
class SubscriptionCompletedScreen extends StatefulWidget {
  const SubscriptionCompletedScreen({super.key, this.onBack, this.onDone});
  final VoidCallback? onBack;
  /// Closes the popup and leaves for the home screen.
  final VoidCallback? onDone;

  static const connectLabel = 'Подключить';
  static const popupTitle = 'Тариф активирован!';
  static const popupText = 'Можно начинать заниматься';
  static const popupDelay = Duration(milliseconds: 1500);

  @override
  State<SubscriptionCompletedScreen> createState() =>
      _SubscriptionCompletedScreenState();
}

class _SubscriptionCompletedScreenState
    extends State<SubscriptionCompletedScreen> {
  bool _activated = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SubscriptionCompletedScreen.popupDelay,
        () => mounted ? setState(() => _activated = true) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(key: const Key('subscription-completed-background'),
      child: Stack(children: [
        SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.only(left: 21, top: 114, bottom: 160),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < subscriptionPlans.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.lg),
              PlanCard(
                title: subscriptionPlans[i].title,
                price: subscriptionPlans[i].price,
                priceRub: subscriptionPlans[i].priceRub,
                trial: subscriptionPlans[i].trial,
                features: subscriptionPlans[i].features,
              ),
            ],
          ]),
        )),
        Positioned(left: 12, top: 30, child: SettingsHeader(
            onTap: widget.onBack,
            buttonKey: const Key('subscription-completed-back'))),
        Positioned(left: 205, top: 755, child: SizedBox(
          width: 180, height: AppControlSize.buttonHeight,
          child: AppButton(
            label: SubscriptionCompletedScreen.connectLabel,
            variant: AppButtonVariant.dark, fullWidth: true,
            onPressed: () => setState(() => _activated = true),
          ),
        )),
        if (_activated) ...[
          Positioned.fill(child: IgnorePointer(child: Container(
            key: const Key('subscription-activated-scrim'),
            color: FigmaTokens.colorBlack900.withValues(alpha: 0.25)))),
          Center(child: InfoPopup(
            key: const Key('subscription-activated-popup'),
            title: SubscriptionCompletedScreen.popupTitle,
            text: SubscriptionCompletedScreen.popupText,
            width: 287, height: 136, textWidth: 239,
            onTap: widget.onDone,
          )),
        ],
      ])),
  );
}
