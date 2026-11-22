// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/auth_intro.dart';
import '../../design_system/molecules/sign_in_form.dart';

/// Final Figma frame 227:1974, 390 x 844. Geometry is measured, not Variables.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key, this.onBack, this.onSubmit,
    this.onForgotPassword, this.onGoogle});
  final VoidCallback? onBack, onSubmit, onForgotPassword, onGoogle;

  static const _contentWidth = 318.0;
  static const _contentTop = 94.0;
  static const _backLeft = 34.0;
  static const _backTop = 32.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('sign-in-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        // Frame 227:1974: bluegray-50 solid to 47.1%, then to bluegray-100.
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
                key: const Key('sign-in-content'),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AuthIntro(title: 'С возвращением!', titleBoxHeight: 31),
                  const SizedBox(height: AppSpacing.xxxl),
                  SignInForm(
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
              key: const Key('sign-in-back'),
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
