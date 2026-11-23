// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../inputs/app_text_field.dart';
import 'password_visibility_toggle.dart';

/// Password input with the exported eye toggle.
///
/// The same pair repeats in sign-in, reset password and settings, so the
/// visibility state lives here and the caller only sees text, errors and
/// callbacks.
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, this.hintText = 'Пароль', this.controller,
      this.onChanged, this.onSubmitted, this.kind = AppInputKind.email,
      this.errorText, this.autofillHints, this.textInputAction});
  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged, onSubmitted;
  final AppInputKind kind;
  final String? errorText;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) => AppTextField(
    controller: widget.controller,
    onChanged: widget.onChanged,
    onSubmitted: widget.onSubmitted,
    hintText: widget.hintText,
    kind: widget.kind,
    errorText: widget.errorText,
    autofillHints: widget.autofillHints,
    obscureText: _obscured,
    textInputAction: widget.textInputAction ?? TextInputAction.done,
    suffixWidth: PasswordVisibilityToggle.hitSize,
    suffix: PasswordVisibilityToggle(
      obscured: _obscured,
      onPressed: () => setState(() => _obscured = !_obscured),
    ),
  );
}
