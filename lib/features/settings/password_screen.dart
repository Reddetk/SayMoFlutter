// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../design_system/icons/app_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/molecules/password_field.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 519:3237, 390 x 844.
class PasswordScreen extends StatelessWidget {
  const PasswordScreen({super.key, this.onBack, this.onConfirm,
      this.onOldChanged, this.onNewChanged, this.onRepeatChanged});
  final VoidCallback? onBack, onConfirm;
  final ValueChanged<String>? onOldChanged, onNewChanged, onRepeatChanged;

  static const title = 'Изменить пароль';
  static const subtitle = 'Введите старый пароль, а затем придумайте новый '
      'пароль и впишите его дважды';
  static const oldHint = 'Старый пароль';
  static const newHint = 'Новый пароль';
  static const confirmLabel = 'Подтвердить';

  static const _left = 12.0;
  static const _width = 366.0;
  static const _fieldLeft = 51.0;
  static const _fieldWidth = 289.0;
  static const _fieldTop = 338.0;
  static const _fieldGap = 32.0;
  static const _buttonLeft = 102.0;
  static const _buttonTop = 730.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('password-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SingleChildScrollView(child: SizedBox(height: 844, child: Stack(children: [
        Positioned(left: _left, top: 30, child: SizedBox(width: _width,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: AppControlSize.headerHeight, child: Stack(children: [
            Positioned(left: 0, top: 0, child: Semantics(
              button: true, label: 'Назад',
              child: GestureDetector(
                key: const Key('password-back'),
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
        ]))),
        // Frame: 298-wide three-line hint at 46/234.
        const Positioned(left: 46, top: 234, child: SizedBox(width: 298,
          child: AppText(subtitle, variant: AppTextVariant.body,
              maxLines: 3))),
        Positioned(left: _fieldLeft, top: _fieldTop, child: Column(children: [
          SizedBox(width: _fieldWidth, child: PasswordField(
            hintText: oldHint, onChanged: onOldChanged,
            autofillHints: const [AutofillHints.password])),
          const SizedBox(height: _fieldGap),
          SizedBox(width: _fieldWidth, child: PasswordField(
            hintText: newHint, onChanged: onNewChanged,
            autofillHints: const [AutofillHints.newPassword])),
          const SizedBox(height: _fieldGap),
          SizedBox(width: _fieldWidth, child: PasswordField(
            hintText: newHint, onChanged: onRepeatChanged,
            autofillHints: const [AutofillHints.newPassword],
            onSubmitted: (_) => onConfirm?.call())),
        ])),
        Positioned(left: _buttonLeft, top: _buttonTop,
          child: AppButton(label: confirmLabel, onPressed: onConfirm)),
      ]))),
    ),
  );
}
