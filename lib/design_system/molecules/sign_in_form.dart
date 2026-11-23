// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../buttons/app_button.dart';
import '../foundation/glow_pulse.dart';
import '../inputs/app_text_field.dart';
import 'password_field.dart';
import 'text_link.dart';
import '../assets/app_assets.dart';

/// Sign-in form: email, password, "forgot password" and the two actions.
///
/// Frame 227:1974: fields 290x54 with 32 between them, the link 20 below the
/// fields, then 96 before the buttons and 32 between the buttons.
/// Holds only transient input state; navigation and submission are callbacks.
class SignInForm extends StatefulWidget {
  const SignInForm({super.key, this.emailController, this.passwordController,
    this.onEmailChanged, this.onPasswordChanged, this.onSubmit,
    this.onForgotPassword, this.onGoogle, this.emailError, this.passwordError});
  final TextEditingController? emailController;
  final TextEditingController? passwordController;
  final ValueChanged<String>? onEmailChanged, onPasswordChanged;
  final VoidCallback? onSubmit, onForgotPassword, onGoogle;
  /// Error texts from the frame's error state (227:2013); null means no error.
  final String? emailError, passwordError;

  static const emailHint = 'Введите email';
  static const passwordHint = 'Введите пароль';

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  @override
  Widget build(BuildContext context) => AutofillGroup(child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: _formWidth, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            controller: widget.emailController,
            onChanged: widget.onEmailChanged,
            hintText: SignInForm.emailHint,
            errorText: widget.emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            suffix: SvgPicture.asset(
              AppAssets.messageAlt,
              width: _trailingSize, height: _trailingSize,
              colorFilter: const ColorFilter.mode(
                  FigmaTokens.colorTextSecondary, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PasswordField(
            controller: widget.passwordController,
            onChanged: widget.onPasswordChanged,
            onSubmitted: (_) => widget.onSubmit?.call(),
            hintText: SignInForm.passwordHint,
            errorText: widget.passwordError,
            autofillHints: const [AutofillHints.password],
          ),
          const SizedBox(height: AppSpacing.ml),
          // Frame 227:1974: the link is a 31 px text line aligned to the form's
          // right edge, not a 56 px button box.
          TextLink(label: 'Забыли пароль?', onTap: widget.onForgotPassword,
              underline: true),
        ],
      )),
      const SizedBox(height: AppSpacing.s96),
      Column(mainAxisSize: MainAxisSize.min, children: [
        GlowPulse(
          color: FigmaTokens.colorButtonBgDefault,
          borderRadius: BorderRadius.circular(AppRadius.control),
          blurRadius: 20, spreadRadius: 2, maxAlpha: 0.16,
          child: AppButton(label: 'Вход', onPressed: widget.onSubmit),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Войти через Google аккаунт',
          onPressed: widget.onGoogle,
          variant: AppButtonVariant.secondary,
          fullWidth: true,
        ),
      ]),
    ],
  ));

  // Frame 227:1974: form column 290 inside the 318 content column.
  static const double _formWidth = 290;
  static const double _trailingSize = 24;
}
