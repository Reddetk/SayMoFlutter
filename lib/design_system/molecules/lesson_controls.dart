// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../icons/app_icon.dart';
import '../typography/app_text.dart';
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
  const LessonAttachButton({super.key, this.onTap, this.expanded = false,
      this.buttonKey = const Key('lesson-attach')});
  final VoidCallback? onTap;
  /// The lesson page uses `lesson-attach`; the walkthrough overlay draws a
  /// second, non-interactive copy and needs its own key.
  final Key buttonKey;

  /// True once the answer is attached: the 67x65 clip grows into the 246x56
  /// "Занятие выполнено" action of frames 509:911 / 509:755. The frame has no
  /// expanded variant of `Button/Attach`, so the geometry is the exported wide
  /// button, anchored to the clip's right edge.
  final bool expanded;

  static const width = 67.0;
  static const height = 65.0;
  static const expandedWidth = 246.0;
  static const expandedHeight = 56.0;
  static const doneLabel = 'Занятие выполнено';
  /// The morph of the clip into the action, and back.
  static const morph = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, label: expanded ? doneLabel : 'Прикрепить фото',
    child: GestureDetector(
      key: buttonKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: morph, curve: Curves.easeOutCubic,
        width: expanded ? expandedWidth : width,
        height: expanded ? expandedHeight : height,
        decoration: BoxDecoration(
          color: FigmaTokens.colorButtonBgDefault,
          borderRadius: BorderRadius.circular(
              expanded ? AppRadius.control : FigmaTokens.radiusFull),
        ),
        child: Center(child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 140),
          child: expanded
              ? const AppText(doneLabel, key: Key('lesson-attach-done'),
                  variant: AppTextVariant.label, tone: AppTextTone.inverse,
                  maxLines: 1)
              : const AppIcon(AppIconKind.paperClip, size: 62,
                  tone: AppIconTone.inverse),
        )),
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
