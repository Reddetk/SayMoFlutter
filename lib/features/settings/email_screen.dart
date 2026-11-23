// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/inputs/app_text_field.dart';
import '../../design_system/molecules/password_field.dart';
import '../../design_system/molecules/settings_header.dart';
import '../../design_system/typography/app_text.dart';
import '../../design_system/assets/app_assets.dart';

/// Final Figma frame 519:3275, 390 x 844.
class EmailScreen extends StatelessWidget {
  const EmailScreen({super.key, this.onBack, this.onConfirm,
      this.onOldEmailChanged, this.onNewEmailChanged, this.onPasswordChanged});
  final VoidCallback? onBack, onConfirm;
  final ValueChanged<String>? onOldEmailChanged, onNewEmailChanged,
      onPasswordChanged;

  static const title = 'Изменить email';
  static const oldEmailHint = 'Старый email';
  static const newEmailHint = 'Новый email';
  static const passwordHint = 'Пароль';
  static const confirmLabel = 'Подтвердить';

  static const _fieldLeft = 51.0;
  static const _fieldWidth = 289.0;
  static const _fieldTop = 266.0;
  static const _fieldGap = 32.0;

  static Widget _messageIcon() => SvgPicture.asset(
    AppAssets.messageAlt, width: 24, height: 24,
    colorFilter: const ColorFilter.mode(
        FigmaTokens.colorTextSecondary, BlendMode.srcIn));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('email-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SingleChildScrollView(child: SizedBox(height: 844, child: Stack(children: [
        Positioned(left: 12, top: 30, child: SizedBox(width: 366,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
          SettingsHeader(onTap: onBack, buttonKey: const Key('email-back')),
          const SizedBox(height: AppSpacing.xl),
          const AppText(title, variant: AppTextVariant.h2,
              textAlign: TextAlign.center, boxHeight: 44),
        ]))),
        Positioned(left: _fieldLeft, top: _fieldTop, child: Column(children: [
          SizedBox(width: _fieldWidth, child: AppTextField(
            hintText: oldEmailHint, keyboardType: TextInputType.emailAddress,
            suffix: _messageIcon(), onChanged: onOldEmailChanged)),
          const SizedBox(height: _fieldGap),
          SizedBox(width: _fieldWidth, child: AppTextField(
            hintText: newEmailHint, keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            suffix: _messageIcon(), onChanged: onNewEmailChanged)),
          const SizedBox(height: _fieldGap),
          SizedBox(width: _fieldWidth, child: PasswordField(
            hintText: passwordHint, onChanged: onPasswordChanged,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => onConfirm?.call())),
        ])),
        Positioned(left: 102, top: 730,
          child: AppButton(label: confirmLabel, onPressed: onConfirm)),
      ]))),
    ),
  );
}
