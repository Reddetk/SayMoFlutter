// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../assets/app_assets.dart';

/// Eye toggle that reveals the password.
///
/// The frame draws a 24x24 glyph at the right edge of the field. The touch
/// target is 44x44 (Material's minimum for an icon control); the glyph is
/// aligned right inside it, so its painted position does not move and the extra
/// 20 px only shorten the text area, not the layout.
class PasswordVisibilityToggle extends StatelessWidget {
  const PasswordVisibilityToggle({super.key, required this.obscured,
      required this.onPressed, this.glyphSize = 24});
  final bool obscured;
  final VoidCallback onPressed;
  final double glyphSize;

  static const hitSize = 44.0;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const Key('password-visibility'),
    button: true,
    label: obscured ? 'Показать пароль' : 'Скрыть пароль',
    onTap: onPressed,
    child: GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: hitSize,
        height: hitSize,
        child: Align(
          alignment: Alignment.centerRight,
          child: SvgPicture.asset(
            obscured ? AppAssets.visibilityOff : AppAssets.visibility,
            width: glyphSize,
            height: glyphSize,
            colorFilter: const ColorFilter.mode(
                FigmaTokens.colorTextSecondary, BlendMode.srcIn),
          ),
        ),
      ),
    ),
  );
}
