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

  /// Frame 227:1922: the three blocks are placed on the artboard, not stacked
  /// with gaps derived from the rendered text. The gaps used to be 63.54 and
  /// 61.4 (text height compensation), so any font change moved the buttons.
  static const _logoLeft = 27.0;
  static const _logoTop = 98.0;
  static const _logoWidth = 336.40484619140625;
  static const _descriptionLeft = 65.0;
  static const _descriptionTop = 450.0;
  static const _descriptionWidth = 259.0;
  static const _descriptionHeight = 87.0;
  static const _actionsLeft = 51.0;
  static const _actionsTop = 601.0;
  static const _actionsWidth = 287.0;
  static const _frameWidth = 390.0;
  static const _frameHeight = 844.0;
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
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: _frameWidth, height: _frameHeight,
              // The exported box is 87 high while four 22.4 lines need 89.6,
              // so the frame itself clips the last line by 2.6 px: keep the box
              // and the clip instead of pushing the buttons down.
              child: Stack(children: [
                const Positioned(left: _logoLeft, top: _logoTop,
                  child: AppLogo(width: _logoWidth)),
                Positioned(left: _descriptionLeft, top: _descriptionTop,
                  child: SizedBox(width: _descriptionWidth, height: _descriptionHeight,
                    child: ClipRect(child: Align(alignment: Alignment.topLeft, child: Text(description,
                      style: AppTypography.labelMedium
                          .copyWith(color: AppColors.textPrimary),
                      textAlign: TextAlign.left))))),
                Positioned(left: _actionsLeft, top: _actionsTop,
                  child: SizedBox(width: _actionsWidth, child: LaunchActions(
                    onSignIn: onSignIn ?? () => _pending(context, 'Вход'),
                    onTryFree: onTryFree ?? () => _pending(context, 'Пробные занятия'),
                  ))),
              ]),
            ),
          ),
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
