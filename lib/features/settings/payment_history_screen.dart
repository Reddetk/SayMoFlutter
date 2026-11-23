// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/payment_row.dart';
import '../../design_system/molecules/settings_header.dart';
import '../../design_system/typography/app_text.dart';
import 'payment_history_data.dart';

/// Final Figma frame 604:1849, 390 x 844 (the list scrolls past the viewport).
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key, this.onBack, this.onHelp});
  final VoidCallback? onBack, onHelp;

  static const title = 'История платежей';
  static const helpNote =
      'Чтобы отвязать карту - свяжитесь с администратором';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('payments-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SingleChildScrollView(child: SizedBox(width: 390, child: Stack(children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm, top: 30),
          child: SizedBox(width: 366, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, children: [
            SettingsHeader(onTap: onBack, buttonKey: const Key('payments-back')),
            const SizedBox(height: AppSpacing.xl),
            const AppText(title, variant: AppTextVariant.h2,
                textAlign: TextAlign.center, boxHeight: 44),
            const SizedBox(height: AppSpacing.xl),
            for (var i = 0; i < paymentHistory.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              PaymentRow(date: paymentHistory[i].date, plan: paymentHistory[i].plan,
                  price: paymentHistory[i].amount, status: paymentHistory[i].status,
                  statusLeft: paymentHistory[i].statusLeft,
                  tone: paymentHistory[i].tone),
            ],
            const SizedBox(height: 160),
          ])),
        ),
      ]))),
    ),
  );
}
