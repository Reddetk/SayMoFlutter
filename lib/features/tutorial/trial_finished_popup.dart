// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/typography/app_text.dart';

/// End-of-trial popup (Popup/Buttons, 509:957, 270x386, radius 20).
///
/// "Отлично! Вы завершили три пробных занятия" at 24/24, the registration
/// reason at 24/136, and two 222x56 actions: "Регистрация" at 24/226 and the
/// secondary "Позже" at 24/306.
class TrialFinishedPopup extends StatelessWidget {
  const TrialFinishedPopup({super.key, this.onRegister, this.onLater});
  final VoidCallback? onRegister, onLater;

  static const width = 270.0;
  static const height = 386.0;
  static const title = 'Отлично! \nВы завершили три \nпробных занятия';
  static const body = 'Зарегистрируйтесь, чтобы продолжить и сохранить прогресс';
  static const registerLabel = 'Регистрация';
  static const laterLabel = 'Позже';

  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    decoration: BoxDecoration(
      color: FigmaTokens.colorBackgroundSurfaceRaised,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      boxShadow: AppShadows.card,
    ),
    child: Stack(children: [
      const Positioned(left: 24, top: 24, width: 222,
        child: AppText(title, variant: AppTextVariant.h3)),
      const Positioned(left: 24, top: 136, width: 216,
        child: AppText(body, variant: AppTextVariant.body,
            tone: AppTextTone.secondary)),
      Positioned(left: 24, top: 226, child: SizedBox(
        width: 222, height: 56,
        child: AppButton(label: registerLabel, fullWidth: true,
            onPressed: onRegister))),
      Positioned(left: 24, top: 306, child: SizedBox(
        width: 222, height: 56,
        child: AppButton(label: laterLabel, fullWidth: true,
            variant: AppButtonVariant.secondary, onPressed: onLater))),
    ]),
  );
}
