// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../typography/app_text.dart';

/// Inline text action: no button box, because the frames use a bare 24 px text
/// line. Alignment is part of the molecule: 227:1974 puts it at the right edge
/// of the form, 227:2053 centres it.
///
/// `underline` follows the frame, not a global style: 227:1974, 227:2064 and
/// 519:3690 export an underlined link, 229:2677 does not.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, this.onTap,
      this.alignment = Alignment.centerRight, this.underline = false});
  final String label;
  final VoidCallback? onTap;
  final Alignment alignment;
  final bool underline;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: Semantics(
      key: const Key('text-link'),
      button: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DefaultTextStyle.merge(
          style: const TextStyle(),
          child: AppText(label, variant: AppTextVariant.label, tone: AppTextTone.secondary,
              boxHeight: 31, underline: underline),
        ),
      ),
    ),
  );
}
