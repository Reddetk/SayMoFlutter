// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/payment_row.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 604:1849, 390 x 844 (the list scrolls past the viewport).
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key, this.onBack, this.onHelp});
  final VoidCallback? onBack, onHelp;

  static const title = 'История платежей';
  static const helpNote =
      'Чтобы отвязать карту - свяжитесь с администратором';
  /// The last number is the exported status x for that row.
  static const statusLefts = [192.0, 176.0, 231.0, 176.0, 176.0];

  static const rows = <List<String>>[
    ['01/05/2026', 'Шаг за шагом', '27 BYN', 'В обработке'],
    ['01/04/2026', 'Шаг за шагом', '27 BYN', 'Подтвержден'],
    ['01/04/2026', 'Шаг за шагом', '27 BYN', 'Отклонен'],
    ['01/03/2026', 'Шаг за шагом', '27 BYN', 'Подтвержден'],
    ['01/02/2026', 'Шаг за шагом', '27 BYN', 'Подтвержден'],
  ];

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
            SizedBox(height: AppControlSize.headerHeight, child: Stack(children: [
              Positioned(left: 0, top: 0, child: Semantics(
                button: true, label: 'Назад',
                child: GestureDetector(
                  key: const Key('payments-back'),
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
            const AppText(title, variant: AppTextVariant.h2,
                textAlign: TextAlign.center, boxHeight: 44),
            const SizedBox(height: AppSpacing.xl),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              PaymentRow(date: rows[i][0], plan: rows[i][1],
                  price: rows[i][2], status: rows[i][3],
                  statusLeft: statusLefts[i]),
            ],
            const SizedBox(height: 160),
          ])),
        ),
      ]))),
    ),
  );
}
