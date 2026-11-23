// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/app_spinner.dart';
import '../../design_system/typography/app_text.dart';

/// Frames 645:1163 (Loading) and 649:3208 (Loading / Payment): the accent
/// background, the 24/32 caption of the payment state at 49/245 and the
/// 104x104 spinner at 143/370.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, this.payment = false, this.animate = true});
  final bool payment;
  final bool animate;

  static const paymentLabel = 'Платеж обрабатывается';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundAccent,
    body: Center(child: SizedBox(width: 390, height: 844, child: Stack(children: [
      if (payment) const Positioned(left: 49, top: 245, child: SizedBox(width: 293,
        child: AppText(paymentLabel, variant: AppTextVariant.h3,
            textAlign: TextAlign.center, boxHeight: 32))),
      Positioned(left: 143, top: 370, child: AppSpinner(animate: animate)),
    ]))),
  );
}
