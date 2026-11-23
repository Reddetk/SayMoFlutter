// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/inputs/app_text_field.dart';
import '../../design_system/molecules/text_link.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 519:3690, 390 x 844.
class SecurityCodeScreen extends StatelessWidget {
  const SecurityCodeScreen({super.key, this.onBack, this.onConfirm,
      this.onResend, this.onChanged});
  final VoidCallback? onBack, onConfirm, onResend;
  final ValueChanged<String>? onChanged;

  /// Exported string: two hard breaks, three lines in a 160 px box.
  static const title = 'Введите код, который мы \nвыслали вам \nна email';
  static const hint = 'Код';
  static const confirmLabel = 'Подтвердить';
  static const resendLabel = 'Отправить код повторно';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('security-code-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SingleChildScrollView(child: SizedBox(height: 844, child: Stack(children: [
        Positioned(left: 12, top: 30, child: SizedBox(width: 366, height: 64,
          child: Stack(children: [
          Positioned(left: 0, top: 0, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: const Key('security-code-back'),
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
        const Positioned(left: 38, top: 126, child: SizedBox(width: 315,
          child: AppText(title, variant: AppTextVariant.h2,
              textAlign: TextAlign.center, boxHeight: 160))),
        Positioned(left: 51, top: 350, child: SizedBox(width: 289,
          child: AppTextField(
            hintText: hint, keyboardType: TextInputType.number,
            onChanged: onChanged,
            onSubmitted: (_) => onConfirm?.call(),
            suffix: SvgPicture.asset('assets/icons/https.svg',
              width: 24, height: 24,
              colorFilter: const ColorFilter.mode(
                  FigmaTokens.colorTextSecondary, BlendMode.srcIn)),
          ))),
        Positioned(left: 102, top: 436,
          child: AppButton(label: confirmLabel, onPressed: onConfirm)),
        Positioned(left: 85, top: 512, child: SizedBox(width: 220,
          child: TextLink(label: resendLabel, onTap: onResend,
              alignment: Alignment.center))),
      ]))),
    ),
  );
}
