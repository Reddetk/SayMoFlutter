// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../buttons/app_button.dart';
import '../inputs/app_text_field.dart';
import '../typography/app_text.dart';

/// The two roles the frame offers for "Продолжить как:".
enum SignUpRole { patient, relative }

/// Sign-up form: first/last name, the role caption and the two role buttons.
///
/// Frame 229:2624: fields 290 wide with 32 between them, 96 to the h3 caption,
/// 32 to a 180-wide, 56-high stack of role buttons with 24 between them.
/// Holds no state: the chosen role goes out through [onRoleSelected].
class SignUpForm extends StatelessWidget {
  const SignUpForm({super.key, this.firstNameController, this.lastNameController,
    this.onFirstNameChanged, this.onLastNameChanged, this.onRoleSelected});
  final TextEditingController? firstNameController, lastNameController;
  final ValueChanged<String>? onFirstNameChanged, onLastNameChanged;
  final ValueChanged<SignUpRole>? onRoleSelected;

  static const firstNameHint = 'Введите имя';
  static const lastNameHint = 'Введите фамилию';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(width: _formWidth, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            controller: firstNameController,
            onChanged: onFirstNameChanged,
            hintText: firstNameHint,
            kind: AppInputKind.standard,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            controller: lastNameController,
            onChanged: onLastNameChanged,
            hintText: lastNameHint,
            kind: AppInputKind.standard,
            textInputAction: TextInputAction.done,
          ),
        ],
      )),
      const SizedBox(height: AppSpacing.s96),
      const SizedBox(width: _formWidth, child: Align(
        alignment: Alignment.centerLeft,
        child: AppText('Продолжить как:',
            variant: AppTextVariant.h3, textAlign: TextAlign.start,
            maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
      )),
      const SizedBox(height: AppSpacing.xl),
      SizedBox(width: _roleWidth, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            label: 'Пациент',
            onPressed: () => onRoleSelected?.call(SignUpRole.patient),
            fullWidth: true,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Родственник',
            onPressed: () => onRoleSelected?.call(SignUpRole.relative),
            fullWidth: true,
          ),
        ],
      )),
    ],
  );

  // Frame 229:2624: inputs 290, role buttons 180.
  static const double _formWidth = 290;
  static const double _roleWidth = 180;
}
