// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../buttons/app_button.dart';
import '../inputs/app_text_field.dart';
import '../typography/app_text.dart';

/// Sign-in form: email, password, "forgot password" and the two actions.
///
/// Frame 227:1974: fields 290x54 with 32 between them, the link 20 below the
/// fields, then 96 before the buttons and 32 between the buttons.
/// Holds only transient input state; navigation and submission are callbacks.
class SignInForm extends StatefulWidget {
  const SignInForm({super.key, this.emailController, this.passwordController,
    this.onEmailChanged, this.onPasswordChanged, this.onSubmit,
    this.onForgotPassword, this.onGoogle});
  final TextEditingController? emailController;
  final TextEditingController? passwordController;
  final ValueChanged<String>? onEmailChanged, onPasswordChanged;
  final VoidCallback? onSubmit, onForgotPassword, onGoogle;

  static const emailHint = 'Введите email';
  static const passwordHint = 'Введите пароль';

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: _formWidth, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            controller: widget.emailController,
            onChanged: widget.onEmailChanged,
            hintText: SignInForm.emailHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            suffix: SvgPicture.asset(
              'assets/icons/message_alt_fill.svg',
              width: _trailingSize, height: _trailingSize,
              colorFilter: const ColorFilter.mode(
                  FigmaTokens.colorTextSecondary, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            controller: widget.passwordController,
            onChanged: widget.onPasswordChanged,
            onSubmitted: (_) => widget.onSubmit?.call(),
            hintText: SignInForm.passwordHint,
            obscureText: _obscured,
            textInputAction: TextInputAction.done,
            suffix: _PasswordVisibilityToggle(
              obscured: _obscured,
              onPressed: () => setState(() => _obscured = !_obscured),
            ),
          ),
          const SizedBox(height: AppSpacing.ml),
          // Frame 227:1974: the link is a 31 px text line aligned to the form's
          // right edge, not a 56 px button box.
          Align(alignment: Alignment.centerRight, child: _TextLink(
            label: 'Забыли пароль?',
            onTap: widget.onForgotPassword,
          )),
        ],
      )),
      const SizedBox(height: AppSpacing.s96),
      Column(mainAxisSize: MainAxisSize.min, children: [
        AppButton(label: 'Вход', onPressed: widget.onSubmit),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'Войти через Google аккаунт',
          onPressed: widget.onGoogle,
          variant: AppButtonVariant.secondary,
          fullWidth: true,
        ),
      ]),
    ],
  );

  // Frame 227:1974: form column 290 inside the 318 content column.
  static const double _formWidth = 290;
  static const double _trailingSize = 24;
}

/// Inline link: text with a tap action, no button box (frame has a 31 px line).
class _TextLink extends StatelessWidget {
  const _TextLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AppText(label, variant: AppTextVariant.label, tone: AppTextTone.secondary),
    ),
  );
}

/// Eye toggle. The design uses Material's `visibility_off` glyph (instance
/// `visibility_off` in 227:1974); the SVG export for it does not exist yet, so
/// the glyph comes from Material Icons at the exported 24x24 frame.
class _PasswordVisibilityToggle extends StatelessWidget {
  const _PasswordVisibilityToggle({required this.obscured, required this.onPressed});
  final bool obscured;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const Key('password-visibility'),
    button: true,
    label: obscured ? 'Показать пароль' : 'Скрыть пароль',
    onTap: onPressed,
    child: GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(width: 24, height: 24, child: Center(child: Icon(
        obscured ? Icons.visibility_off : Icons.visibility,
        size: 24, color: FigmaTokens.colorTextSecondary,
      ))),
    ),
  );
}
