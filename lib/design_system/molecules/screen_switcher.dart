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
/// On viewports narrower than the frame the segments keep their proportion
/// instead of overflowing the row.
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
  static const mainWidth = 139.0;
  static const moreWidth = 208.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fits = constraints.maxWidth >= width;
      final main = _Segment(key: const Key('tab-main'), label: 'Главная',
        fixedWidth: fits ? mainWidth : null,
        active: selected == HomeTab.main, onTap: () => onChanged?.call(HomeTab.main));
      final more = _Segment(key: const Key('tab-more'), label: 'Дополнительно',
        fixedWidth: fits ? moreWidth : null,
        active: selected == HomeTab.more, onTap: () => onChanged?.call(HomeTab.more));
      return Container(
        width: fits ? width : constraints.maxWidth,
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: inset, vertical: verticalInset),
        decoration: BoxDecoration(
          color: FigmaTokens.colorBackgroundSurface,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Row(children: fits
            ? [main, const SizedBox(width: segmentGap), more]
            : [
                Expanded(flex: mainWidth.toInt(), child: main),
                const SizedBox(width: segmentGap),
                Expanded(flex: moreWidth.toInt(), child: more),
              ]),
      );
    },
  );
}

class _Segment extends StatelessWidget {
  const _Segment({super.key, required this.label, required this.active,
    required this.onTap, this.fixedWidth});
  final String label;
  final bool active;
  final VoidCallback onTap;
  final double? fixedWidth;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, selected: active, onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: fixedWidth,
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
