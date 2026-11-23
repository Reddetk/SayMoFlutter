// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';

/// One payment row of frame 604:1849: date at 16/12, plan at 16/52, price at
/// 241/48 and the status at 180/96 inside a 366-wide card.
class PaymentRow extends StatelessWidget {
  const PaymentRow({super.key, required this.date, required this.plan,
      required this.price, required this.status, this.statusLeft = 180,
      this.height = 148});
  final String date, plan, price, status;
  /// Exported per row: 192, 176, 231, 176, 176 on frame 604:1849.
  final double statusLeft;
  final double height;

  static const width = 366.0;

  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    decoration: BoxDecoration(
      color: FigmaTokens.colorButtonInverseBgDefault,
      borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
    ),
    child: Stack(children: [
      Positioned(left: 16, top: 12, child: AppText(date,
          variant: AppTextVariant.body)),
      Positioned(left: 16, top: 52, child: AppText(plan,
          variant: AppTextVariant.label)),
      Positioned(left: 241, top: 48, child: AppText(price,
          variant: AppTextVariant.h3)),
      Positioned(left: statusLeft, top: 96, child: AppText(status,
          variant: AppTextVariant.label)),
    ]),
  );
}
