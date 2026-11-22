// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/reset_password_form.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 227:2077, 390 x 844. Geometry is measured, not Variables.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key, this.onBack, this.onSubmit,
      this.onFirstChanged, this.onSecondChanged});
  final VoidCallback? onBack, onSubmit;
  final ValueChanged<String>? onFirstChanged, onSecondChanged;

  static const title = 'Придумайте новый пароль и введите его дважды';

  static const _contentWidth = 315.0;
  static const _contentTop = 105.0;
  static const _contentLeft = 38.0;
  /// Exported title box; the h2 line is 40, so the box is not the line.
  static const _titleBox = 150.0;
  static const _backLeft = 34.0;
  static const _backTop = 32.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('reset-background'),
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
                key: const Key('reset-content'),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AppText(title, variant: AppTextVariant.h2,
                      textAlign: TextAlign.center, boxHeight: _titleBox),
                  const SizedBox(height: AppSpacing.s96),
                  ResetPasswordForm(
                    onFirstChanged: onFirstChanged,
                    onSecondChanged: onSecondChanged,
                    onSubmit: onSubmit,
                  ),
                ]),
              ),
            )),
          )),
          Positioned(left: _backLeft, top: _backTop, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: const Key('reset-back'),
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
