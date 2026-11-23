// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../icons/app_icon.dart';
import 'back_chevron.dart';

/// The two header controls of the Trial frames: `Button/Lightbulb`
/// (531:1214, 44x44 at 322/32) and `Button/Attach` (531:1210, 67x65 circle at
/// 305/762).
///
/// Both glyphs are the file's own SVGs, exported through the plugin console
/// (`node.exportAsync`), so no shape is substituted.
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
      child: const SizedBox(width: size, height: size,
        child: AppIcon(AppIconKind.lightbulb, size: size,
            tone: AppIconTone.accent)),
    ),
  );
}

class LessonAttachButton extends StatelessWidget {
  const LessonAttachButton({super.key, this.onTap,
      this.buttonKey = const Key('lesson-attach')});
  final VoidCallback? onTap;
  /// The lesson page uses `lesson-attach`; the walkthrough overlay draws a
  /// second, non-interactive copy and needs its own key.
  final Key buttonKey;

  static const width = 67.0;
  static const height = 65.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, label: 'Прикрепить фото',
    child: GestureDetector(
      key: buttonKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width, height: height,
        decoration: const BoxDecoration(
          color: FigmaTokens.colorButtonBgDefault,
          borderRadius: BorderRadius.all(Radius.circular(9999))),
        child: const Center(child: AppIcon(AppIconKind.paperClip, size: 62,
            tone: AppIconTone.inverse)),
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
    child: BackChevron(buttonKey: buttonKey, onTap: onTap));
}
