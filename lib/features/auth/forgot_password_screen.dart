// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/forgot_password_form.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 227:2064, 390 x 844. Geometry is measured, not Variables.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key, this.onBack, this.onSubmit,
      this.onEmailChanged});
  final VoidCallback? onBack, onSubmit;
  final ValueChanged<String>? onEmailChanged;

  static const title = 'Забыли пароль?';

  static const _contentWidth = 320.0;
  static const _contentTop = 154.0;
  static const _backLeft = 34.0;
  static const _backTop = 32.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('forgot-background'),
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
                key: const Key('forgot-content'),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AppText(title, variant: AppTextVariant.h2,
                      textAlign: TextAlign.center, boxHeight: 74),
                  const SizedBox(height: AppSpacing.s128),
                  ForgotPasswordForm(
                    onEmailChanged: onEmailChanged,
                    onSubmit: onSubmit,
                  ),
                ]),
              ),
            )),
          )),
          Positioned(left: _backLeft, top: _backTop, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: const Key('forgot-back'),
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
