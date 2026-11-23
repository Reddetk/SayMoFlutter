// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../buttons/app_button.dart';
import '../inputs/app_text_field.dart';
import 'text_link.dart';
import '../assets/app_assets.dart';

/// Verification code form: one code field with the https icon, the confirm
/// button and the resend link.
///
/// Frame 227:2053: field 289x54, 32 to the 56-high primary button, 20 to a
/// centred resend link. No six-cell mask: the frame has a single field.
class VerificationCodeForm extends StatelessWidget {
  const VerificationCodeForm({super.key, this.controller, this.onChanged,
      this.onSubmit, this.onResend});
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmit, onResend;

  static const hintText = 'Код';
  static const submitLabel = 'Подтвердить';
  static const resendLabel = 'Отправить код повторно';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: _formWidth, child: AppTextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: (_) => onSubmit?.call(),
        hintText: hintText,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        suffix: SvgPicture.asset(
          AppAssets.https,
          width: _trailingSize, height: _trailingSize,
          colorFilter: const ColorFilter.mode(
              FigmaTokens.colorTextSecondary, BlendMode.srcIn),
        ),
      )),
      const SizedBox(height: AppSpacing.xl),
      AppButton(label: submitLabel, onPressed: onSubmit),
      const SizedBox(height: AppSpacing.ml),
      SizedBox(width: _formWidth,
          child: TextLink(label: resendLabel, onTap: onResend,
              alignment: Alignment.center)),
    ],
  );

  // Frame 227:2053: field 289 wide, trailing icon 24.
  static const double _formWidth = 289;
  static const double _trailingSize = 24;
}
