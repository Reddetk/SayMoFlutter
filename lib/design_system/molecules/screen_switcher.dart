// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';

/// The two home tabs the frame offers.
enum HomeTab { main, more }

/// Pill switcher between the main and the secondary home screen.
///
/// Frame 660:1549: 379x64 surface box, radius 20, padding 4/12, 8 between
/// segments; the active segment is a 56-high primary pill with radius 16.
class ScreenSwitcher extends StatelessWidget {
  const ScreenSwitcher({super.key, required this.selected, this.onChanged});
  final HomeTab selected;
  final ValueChanged<HomeTab>? onChanged;

  static const width = 379.0;
  static const height = 64.0;
  static const inset = 12.0;
  static const verticalInset = 4.0;
  static const segmentGap = 8.0;
  static const segmentHeight = 56.0;
  static const radius = 20.0;

  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    padding: const EdgeInsets.symmetric(horizontal: inset, vertical: verticalInset),
    decoration: BoxDecoration(
      color: FigmaTokens.colorBackgroundSurface,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Row(children: [
      _Segment(key: const Key('tab-main'), label: 'Главная', width: 139,
        active: selected == HomeTab.main, onTap: () => onChanged?.call(HomeTab.main)),
      const SizedBox(width: segmentGap),
      _Segment(key: const Key('tab-more'), label: 'Дополнительно', width: 208,
        active: selected == HomeTab.more, onTap: () => onChanged?.call(HomeTab.more)),
    ]),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({super.key, required this.label, required this.active, required this.onTap, required this.width});
  final double width;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, selected: active, onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        height: ScreenSwitcher.segmentHeight,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: active ? FigmaTokens.colorButtonBgDefault : FigmaTokens.colorBackgroundSurface,
          borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
        ),
        child: Center(child: Text(label,
          maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge!.copyWith(
            color: active ? FigmaTokens.colorButtonText : FigmaTokens.colorTextPrimary,
          ))),
      ),
    ),
  );
}
