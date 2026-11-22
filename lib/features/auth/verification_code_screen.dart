// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/verification_code_form.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 227:2053, 390 x 844. Geometry is measured, not Variables.
class VerificationCodeScreen extends StatelessWidget {
  const VerificationCodeScreen({super.key, this.onBack, this.onSubmit,
      this.onResend, this.onCodeChanged});
  final VoidCallback? onBack, onSubmit, onResend;
  final ValueChanged<String>? onCodeChanged;

  /// Exported characters: a hard break after the comma, then a width wrap.
  static const title = 'Введите код, \nкоторый мы выслали на ваш email';

  static const _contentWidth = 353.0;
  static const _contentTop = 104.0;
  static const _contentLeft = 19.0;
  static const _backLeft = 34.0;
  static const _backTop = 32.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('verification-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: LayoutBuilder(builder: (context, viewport) {
        return Stack(children: [
          SingleChildScrollView(child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Align(alignment: Alignment.topLeft, child: Padding(
              padding: const EdgeInsets.only(left: _contentLeft, top: _contentTop),
              child: SizedBox(width: _contentWidth,
                key: const Key('verification-content'),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AppText(title, variant: AppTextVariant.h2,
                      textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.s128),
                  VerificationCodeForm(
                    onChanged: onCodeChanged,
                    onSubmit: onSubmit,
                    onResend: onResend,
                  ),
                ]),
              ),
            )),
          )),
          Positioned(left: _backLeft, top: _backTop, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: const Key('verification-back'),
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
