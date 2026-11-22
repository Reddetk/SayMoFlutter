// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/auth_intro.dart';
import '../../design_system/molecules/sign_in_form.dart';

/// Final Figma frame 227:2013, 390 x 844. Geometry is measured, not Variables.
///
/// Same layout as Sign In, but both fields are in the exported error state. The
/// exported values live in [demoEmail] / [demoPassword] so the screen itself
/// stays value-agnostic.
class AuthErrorScreen extends StatelessWidget {
  const AuthErrorScreen({super.key, this.onBack, this.onSubmit,
      this.onForgotPassword, this.onGoogle, this.emailController,
      this.passwordController});
  final VoidCallback? onBack, onSubmit, onForgotPassword, onGoogle;
  final TextEditingController? emailController, passwordController;

  static const title = 'С возвращением!';
  static const emailError = 'Неверный email';
  static const passwordError = 'Неверный пароль';

  /// Values the frame shows in the fields.
  static const demoEmail = 'pupkin@gmail.com';
  static const demoPassword = 'password';

  static const _contentWidth = 318.0;
  static const _contentTop = 61.5;
  static const _backLeft = 34.0;
  static const _backTop = 32.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('auth-error-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: LayoutBuilder(builder: (context, viewport) {
        return Stack(children: [
          SingleChildScrollView(child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Align(alignment: Alignment.topCenter, child: Padding(
              padding: const EdgeInsets.only(top: _contentTop),
              child: SizedBox(width: _contentWidth,
                key: const Key('auth-error-content'),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AuthIntro(title: title, titleBoxHeight: 31),
                  const SizedBox(height: AppSpacing.xxxl),
                  SignInForm(
                    emailController: emailController,
                    passwordController: passwordController,
                    emailError: emailError,
                    passwordError: passwordError,
                    onSubmit: onSubmit,
                    onForgotPassword: onForgotPassword,
                    onGoogle: onGoogle,
                  ),
                ]),
              ),
            )),
          )),
          Positioned(left: _backLeft, top: _backTop, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: const Key('auth-error-back'),
              onTap: onBack,
              behavior: HitTestBehavior.opaque,
              child: const AppIcon(AppIconKind.chevronLeft),
            ),
          )),
        ]);
      }),
    ),
  );
}
