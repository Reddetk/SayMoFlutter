// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';
import '../foundation/app_control_state.dart';
import 'app_button_policy.dart';
export 'app_button_policy.dart' show AppButtonVariant;

class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed,
    this.variant = AppButtonVariant.primary, this.isLoading = false,
    this.fullWidth = false, this.showShadow = true, this.focusNode,
    this.height = AppControlSize.buttonHeight, this.maxLines = 1});
  /// Named geometry preset; backward-compatible with inverse + showShadow:false.
  const AppButton.inverseLaunch({super.key, required this.label, required this.onPressed,
    this.isLoading = false, this.fullWidth = false, this.focusNode})
      : variant = AppButtonVariant.inverse, showShadow = false,
        height = AppControlSize.buttonHeight, maxLines = 1;
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading, fullWidth, showShadow;
  final FocusNode? focusNode;
  /// Frame 604:1740 has a 144x80 two-line action, so the height is a parameter.
  final double height;
  /// 2 for the two-line action above; every other button is a single line.
  final int maxLines;

  AppControlState _state(Set<WidgetState> states) => AppControlState.resolve(states, isLoading: isLoading);

  /// Buttons in this design are a single line of 18/24 text: a wrapped label
  /// would break the exported 56 px height, so the text overflows instead of
  /// wrapping (frame 227:1974 puts 258 px of text in a 254 px content box).
  /// The plan-change action is the one exported two-line button.
  Text _label(String text) => Text(text, textAlign: TextAlign.center,
      maxLines: maxLines, softWrap: maxLines > 1, overflow: TextOverflow.visible);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: fullWidth ? double.infinity : null,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        boxShadow: showShadow && variant != AppButtonVariant.text && onPressed != null && !isLoading
            ? AppShadows.control : null,
      ),
      child: TextButton(
        onPressed: isLoading ? null : onPressed, focusNode: focusNode,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => AppButtonPolicy.palette(variant, _state(s)).background),
          foregroundColor: WidgetStateProperty.resolveWith((s) => AppButtonPolicy.palette(variant, _state(s)).foreground),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          textStyle: WidgetStatePropertyAll(AppTypography.label),
          minimumSize: WidgetStatePropertyAll(Size(0, height)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(
            horizontal: AppControlSize.buttonPaddingH, vertical: AppControlSize.buttonPaddingV)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.control))),
          side: WidgetStateProperty.resolveWith((s) => AppButtonPolicy.border(_state(s))),
          elevation: const WidgetStatePropertyAll(0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          animationDuration: AppButtonPolicy.transitionDuration,
        ),
        child: isLoading ? Semantics(
          liveRegion: true, label: 'Загрузка: $label',
          child: ExcludeSemantics(child: Stack(alignment: Alignment.center, children: [
            Opacity(opacity: 0, child: _label(label)),
            const SizedBox(width: AppSpacing.ml, height: AppSpacing.ml,
              child: CircularProgressIndicator(strokeWidth: AppStroke.input, color: FigmaTokens.colorTextPrimary)),
          ])),
        ) : _label(label),
      ),
    ),
  );
}
