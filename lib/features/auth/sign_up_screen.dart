// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/auth_intro.dart';
import '../../design_system/molecules/sign_up_form.dart';
export '../../design_system/molecules/sign_up_form.dart' show SignUpRole;

/// Final Figma frame 229:2624, 390 x 844. Geometry is measured, not Variables.
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key, this.onBack, this.onFirstNameChanged,
    this.onLastNameChanged, this.onRoleSelected});
  final VoidCallback? onBack;
  final ValueChanged<String>? onFirstNameChanged, onLastNameChanged;
  final ValueChanged<SignUpRole>? onRoleSelected;

  static const _contentWidth = 296.0;
  static const _contentTop = 84.0;
  static const _backLeft = 34.0;
  static const _backTop = 32.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('sign-up-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        // Same exported gradient as the sign-in frame: 0.471 stops.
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
                key: const Key('sign-up-content'),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AuthIntro(title: 'Добро пожаловать!'),
                  const SizedBox(height: AppSpacing.xxxl),
                  SignUpForm(
                    onFirstNameChanged: onFirstNameChanged,
                    onLastNameChanged: onLastNameChanged,
                    onRoleSelected: onRoleSelected,
                  ),
                ]),
              ),
            )),
          )),
          Positioned(left: _backLeft, top: _backTop, child: Semantics(
            button: true, label: 'Назад',
            child: GestureDetector(
              key: const Key('sign-up-back'),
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
