// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../buttons/app_button.dart';
import '../inputs/app_text_field.dart';
import '../assets/app_assets.dart';

/// Forgot-password form: one email field with the message icon and the
/// "Отправить код" button.
///
/// Frame 227:2064: field 289x54, 32 to the 56-high primary button. There is no
/// resend link here, unlike the verification form.
class ForgotPasswordForm extends StatelessWidget {
  const ForgotPasswordForm({super.key, this.controller, this.onEmailChanged,
      this.onSubmit});
  final TextEditingController? controller;
  final ValueChanged<String>? onEmailChanged;
  final VoidCallback? onSubmit;

  static const hintText = 'Введите email';
  static const submitLabel = 'Отправить код';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: _formWidth, child: AppTextField(
        controller: controller,
        onChanged: onEmailChanged,
        onSubmitted: (_) => onSubmit?.call(),
        hintText: hintText,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        suffix: SvgPicture.asset(
          AppAssets.messageAlt,
          width: _trailingSize, height: _trailingSize,
          colorFilter: const ColorFilter.mode(
              FigmaTokens.colorTextSecondary, BlendMode.srcIn),
        ),
      )),
      const SizedBox(height: AppSpacing.xl),
      AppButton(label: submitLabel, onPressed: onSubmit),
    ],
  );

  // Frame 227:2064: field 289 wide, trailing icon 24.
  static const double _formWidth = 289;
  static const double _trailingSize = 24;
}
