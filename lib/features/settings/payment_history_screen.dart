// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/help_button.dart';
import '../../design_system/molecules/payment_row.dart';
import '../../design_system/molecules/settings_header.dart';
import '../../design_system/typography/app_text.dart';
import 'payment_history_data.dart';
import '../../design_system/foundation/app_background.dart';

/// Final Figma frame 604:1849, 390 x 844.
///
/// Header and the centred title, the list from 202 and the sticky 390x160 green
/// panel at 684 with the card note and the "Помощь" action.
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key, this.onBack, this.onHelp});
  final VoidCallback? onBack, onHelp;

  static const title = 'История платежей';
  static const helpNote =
      'Чтобы отвязать карту - свяжитесь с администратором';
  static const helpPanelTop = 684.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppBackground(key: const Key('payments-background'), child: Stack(
      children: [
        SingleChildScrollView(child: SizedBox(width: 390, child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm, top: 30),
          child: SizedBox(width: 366, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, children: [
            SettingsHeader(onTap: onBack, buttonKey: const Key('payments-back')),
            const SizedBox(height: AppSpacing.xl),
            const SizedBox(width: 366, child: AppText(title,
                variant: AppTextVariant.h2, textAlign: TextAlign.center,
                boxHeight: 44)),
            const SizedBox(height: AppSpacing.xl),
            for (var i = 0; i < paymentHistory.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              PaymentRow(date: paymentHistory[i].date, plan: paymentHistory[i].plan,
                  price: paymentHistory[i].amount, status: paymentHistory[i].status,
                  statusLeft: paymentHistory[i].statusLeft,
                  tone: paymentHistory[i].tone),
            ],
            // Room for the sticky panel so the last row can still be read.
            const SizedBox(height: 160),
          ])),
        ))),
        Positioned(left: 0, top: helpPanelTop, child: _HelpPanel(onHelp: onHelp)),
      ],
    )),
  );
}

/// Frame 335: 390x160 of `green200`, the note at 58/12 and the 195x57 action
/// at 174/81.
class _HelpPanel extends StatelessWidget {
  const _HelpPanel({this.onHelp});
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('payments-help-panel'),
    width: 390, height: 160,
    color: FigmaTokens.colorGreen200,
    child: Stack(children: [
      const Positioned(left: 58, top: 12, width: 274,
        child: AppText(PaymentHistoryScreen.helpNote,
            variant: AppTextVariant.body)),
      Positioned(left: 174, top: 81, child: HelpButton(onTap: onHelp)),
    ]),
  );
}
