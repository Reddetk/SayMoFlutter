// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../icons/app_icon.dart';

/// The two header controls the Trial frames export but Figma will not give us.
///
/// `Button/Lightbulb` (531:1214, 44x44 at 322/32) and `Button/Attach`
/// (531:1210, 67x65 circle at 305/762) cannot be exported: both node ids and a
/// name walk return null in the live file (see docs/qa/icon-export-gap.md), and
/// their parent frames are not reachable either, so no raster crop is possible.
///
/// The glyphs below are Material's closest equivalents, drawn at the exported
/// frames as a documented substitution until the plugin export happens.
class LessonHintButton extends StatelessWidget {
  const LessonHintButton({super.key, this.onTap});
  final VoidCallback? onTap;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, label: 'Подсказка',
    child: GestureDetector(
      key: const Key('lesson-hint'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: const SizedBox(width: size, height: size, child: Icon(
        Icons.lightbulb_outline, size: size, color: FigmaTokens.colorTextPrimary)),
    ),
  );
}

class LessonAttachButton extends StatelessWidget {
  const LessonAttachButton({super.key, this.onTap});
  final VoidCallback? onTap;

  static const size = 67.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, label: 'Прикрепить фото',
    child: GestureDetector(
      key: const Key('lesson-attach'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size, height: size,
        decoration: const BoxDecoration(
          color: FigmaTokens.colorButtonBgDefault, shape: BoxShape.circle),
        child: const Center(child: Icon(Icons.attach_file,
            size: 32, color: FigmaTokens.colorButtonText)),
      ),
    ),
  );
}

/// Back chevron of the Trial header, 42x44 at 24/32 (or 25/32).
class LessonBackButton extends StatelessWidget {
  const LessonBackButton({super.key, required this.buttonKey, this.onTap,
      this.left = 24});
  final Key buttonKey;
  final VoidCallback? onTap;
  final double left;

  @override
  Widget build(BuildContext context) => Positioned(left: left, top: 32,
    child: Semantics(button: true, label: 'Назад',
      child: GestureDetector(key: buttonKey, onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: const AppIcon(AppIconKind.chevronLeft))));
}
