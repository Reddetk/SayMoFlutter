// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../design_system/icons/app_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/typography/app_text.dart';

/// Frames 519:3572 (upgrade) and 519:3600 (downgrade): the same screen with a
/// different notice, a 1 px lower text block and button.
class PlanChangeNoticeScreen extends StatelessWidget {
  const PlanChangeNoticeScreen({super.key, required this.upgrade,
      this.onBack, this.onConfirm});
  final bool upgrade;
  final VoidCallback? onBack, onConfirm;

  static const upgradeText = 'Новый тариф начнется прямо сейчас.\n'
      'Дополнительно спишется [сумма] \nза оставшиеся дни';
  static const downgradeText = 'Новый тариф начнется [дата следующего периода]. '
      'До этого дня действует текущий тариф';
  static const confirmLabel = 'Подтвердить';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: Key(upgrade ? 'upgrade-background' : 'downgrade-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SizedBox(height: 844, child: Stack(children: [
        Positioned(left: 12, top: 30, child: SizedBox(width: 366, height: 64,
          child: Stack(children: [
          Positioned(left: 0, top: 0, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: Key(upgrade ? 'upgrade-back' : 'downgrade-back'),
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
        ]))),
        // Frame: 281x160 notice at 55/298 (upgrade) or 55/299 (downgrade).
        Positioned(left: 55, top: upgrade ? 298 : 299, child: SizedBox(width: 281,
          child: AppText(upgrade ? upgradeText : downgradeText,
              variant: AppTextVariant.h3, boxHeight: 160))),
        Positioned(left: 102, top: upgrade ? 490 : 491,
          child: AppButton(label: confirmLabel, onPressed: onConfirm)),
      ])),
    ),
  );
}
