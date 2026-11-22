import 'dart:math' as math;
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';
import '../../design_system/branding/app_logo.dart';
import '../../design_system/buttons/app_button.dart';

/// Final Figma frame 227:1922, 390 x 844. Geometry is measured, not Variables.
class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key, this.onSignIn, this.onTryFree});
  final VoidCallback? onSignIn, onTryFree;
  static const description = 'Цифровой помощник \n'
      'для восстановления речевых \n'
      'и когнитивных функций\n'
      ' после инсульта и травм головы';
  void _pending(BuildContext context, String destination) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$destination: экран ещё не реализован.'),
    ));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [AppColors.background, AppColors.green200],
      )),
      child: SafeArea(child: LayoutBuilder(builder: (context, viewport) {
        return SingleChildScrollView(child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.maxHeight),
          child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: LayoutBuilder(builder: (context, content) {
              final logoWidth = math.min(336.40484619140625, math.max(0.0, content.maxWidth - 54));
              final textWidth = math.min(259.0, math.max(0.0, content.maxWidth - 48));
              final buttonWidth = math.min(287.0, math.max(0.0, content.maxWidth - 48));
              return Padding(
                padding: const EdgeInsets.only(top: 98, bottom: 107),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  AppLogo(width: logoWidth),
                  const SizedBox(height: 63.53717041015625),
                  SizedBox(width: textWidth, child: Text(description,
                    style: (Theme.of(context).textTheme.labelMedium ?? AppTypography.labelMedium)
                        .copyWith(color: AppColors.textPrimary),
                    textAlign: TextAlign.left,
                  )),
                  const SizedBox(height: 61.4),
                  SizedBox(width: buttonWidth, child: LaunchActions(
                    onSignIn: onSignIn ?? () => _pending(context, 'Вход'),
                    onTryFree: onTryFree ?? () => _pending(context, 'Пробные занятия'),
                  )),
                ]),
              );
            }),
          )),
        ));
      })),
    ),
  );
}

class LaunchActions extends StatelessWidget {
  const LaunchActions({super.key, required this.onSignIn, required this.onTryFree});
  final VoidCallback onSignIn, onTryFree;
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    AppButton(label: 'Вход', onPressed: onSignIn, fullWidth: true),
    const SizedBox(height: AppSpacing.lg),
    AppButton(label: 'Попробовать бесплатно', onPressed: onTryFree,
      variant: AppButtonVariant.inverse, fullWidth: true, showShadow: false),
  ]);
}
