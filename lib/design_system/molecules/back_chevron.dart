// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../icons/app_icon.dart';

/// Back chevron with a touch target wide enough for a finger.
///
/// The exported glyph frame is 42x44. The hit box is 44 wide and the glyph is
/// aligned left, so the chevron keeps its exported position and only the
/// invisible target grows by 2 px.
class BackChevron extends StatelessWidget {
  const BackChevron({super.key, this.onTap, this.buttonKey, this.label = 'Назад'});
  final VoidCallback? onTap;
  final Key? buttonKey;
  final String label;

  static const hitSize = 44.0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      key: buttonKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: const SizedBox(
        width: hitSize,
        height: hitSize,
        child: Align(
          alignment: Alignment.centerLeft,
          child: AppIcon(AppIconKind.chevronLeft),
        ),
      ),
    ),
  );
}
