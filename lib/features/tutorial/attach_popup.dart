// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/icons/app_icon.dart';

/// Photo upload popup of the trial lesson (frame 264, 407x408).
///
/// The paperclip opens it as an overlay: six empty 98 px slots filled with
/// `stateLocked`, a 64 px close circle at 311/8 and the "Занятие выполнено"
/// action at 81/332. The photo and close glyphs are the file's own SVGs.
class AttachPopup extends StatelessWidget {
  const AttachPopup({super.key, this.onClose, this.onDone});
  final VoidCallback? onClose, onDone;

  static const width = 407.0;
  static const height = 408.0;
  static const slot = 98.0;
  static const gap = 24.5;
  static const doneLabel = 'Занятие выполнено';

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width, height: height,
    child: ColoredBox(color: FigmaTokens.colorBackgroundPrimary,
      child: Stack(children: [
        // Close: the white circle is 64 and the glyph frame 44 inside it.
        Positioned(left: 311, top: 8, child: Semantics(
          button: true, label: 'Закрыть',
          child: GestureDetector(
            key: const Key('attach-close'),
            onTap: onClose,
            behavior: HitTestBehavior.opaque,
            child: Container(width: 64, height: 64,
              decoration: const BoxDecoration(
                  color: FigmaTokens.colorButtonInverseBgDefault,
                  shape: BoxShape.circle),
              child: const Center(child: AppIcon(AppIconKind.closeSquare))),
          ),
        )),
        for (var i = 0; i < 6; i++)
          Positioned(
            left: AppSpacing.xl + (i % 3) * (slot + gap),
            top: 84 + (i ~/ 3) * (slot + gap),
            child: Container(
              key: Key('attach-slot-$i'),
              width: slot, height: slot,
              color: FigmaTokens.colorStateLocked,
              child: const Center(child: AppIcon(AppIconKind.photo, size: 44)),
            ),
          ),
        Positioned(left: 81, top: 332, child: SizedBox(
          width: 246, height: 56,
          child: AppButton(label: doneLabel, fullWidth: true, onPressed: onDone),
        )),
      ]),
    ),
  );
}
