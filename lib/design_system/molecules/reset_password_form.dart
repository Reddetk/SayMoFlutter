// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../buttons/app_button.dart';
import 'password_field.dart';

/// New password form: the same password field twice, 32 apart, then the
/// 32-separated primary button.
///
/// Frame 227:2077 gives both fields the same hint ("Новый пароль") and no
/// confirmation label, so the code does not invent one.
class ResetPasswordForm extends StatelessWidget {
  const ResetPasswordForm({super.key, this.firstController,
      this.secondController, this.onFirstChanged, this.onSecondChanged,
      this.onSubmit});
  final TextEditingController? firstController, secondController;
  final ValueChanged<String>? onFirstChanged, onSecondChanged;
  final VoidCallback? onSubmit;

  static const hintText = 'Новый пароль';
  static const submitLabel = 'Сохранить';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: _formWidth, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PasswordField(controller: firstController, hintText: hintText,
              onChanged: onFirstChanged,
              autofillHints: const [AutofillHints.newPassword]),
          const SizedBox(height: AppSpacing.xl),
          PasswordField(controller: secondController, hintText: hintText,
              onChanged: onSecondChanged, onSubmitted: (_) => onSubmit?.call(),
              autofillHints: const [AutofillHints.newPassword]),
        ],
      )),
      const SizedBox(height: AppSpacing.xl),
      AppButton(label: submitLabel, onPressed: onSubmit),
    ],
  );

  static const double _formWidth = 289;
}
