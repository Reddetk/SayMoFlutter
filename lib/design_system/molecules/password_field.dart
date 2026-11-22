// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../inputs/app_text_field.dart';

/// Password input with the exported eye toggle.
///
/// Three forms repeat the same pair (sign-in, reset password twice), so the
/// state lives here and the caller only sees text and callbacks.
class PasswordField extends StatefulWidget {
  const PasswordField({super.key, this.hintText = 'Пароль', this.controller,
      this.onChanged, this.onSubmitted, this.kind = AppInputKind.email});
  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged, onSubmitted;
  final AppInputKind kind;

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
    obscureText: _obscured,
    textInputAction: TextInputAction.done,
    suffix: _PasswordVisibilityToggle(
      obscured: _obscured,
      onPressed: () => setState(() => _obscured = !_obscured),
    ),
  );
}

/// Eye toggle. The design uses Material's `visibility_off` glyph (instances
/// `visibility_off` in 227:1974 and 227:2077); its SVG export does not exist
/// yet, so the glyph comes from Material Icons at the exported 24x24 frame.
class _PasswordVisibilityToggle extends StatelessWidget {
  const _PasswordVisibilityToggle({required this.obscured, required this.onPressed});
  final bool obscured;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const Key('password-visibility'),
    button: true,
    label: obscured ? 'Показать пароль' : 'Скрыть пароль',
    onTap: onPressed,
    child: GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(width: 24, height: 24, child: Center(child: SvgPicture.asset(
        obscured ? 'assets/icons/visibility_off.svg' : 'assets/icons/visibility.svg',
        width: 24, height: 24,
        colorFilter: const ColorFilter.mode(
            FigmaTokens.colorTextSecondary, BlendMode.srcIn),
      ))),
    ),
  );
}
