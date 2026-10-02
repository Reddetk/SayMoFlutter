import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/figma_tokens.dart';

enum AppButtonVariant { primary, secondary, inverse, text }

class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed,
    this.variant = AppButtonVariant.primary, this.isLoading = false,
    this.fullWidth = false, this.showShadow = true, this.focusNode});
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading, fullWidth, showShadow;
  final FocusNode? focusNode;

  Color _background(Set<WidgetState> states) {
    if (variant == AppButtonVariant.text) return Colors.transparent;
    if (states.contains(WidgetState.disabled)) return AppColors.disabled;
    final active = states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed);
    return switch (variant) {
      AppButtonVariant.primary => active ? FigmaTokens.colorButtonBgHover : FigmaTokens.colorButtonBgDefault,
      AppButtonVariant.secondary => active ? FigmaTokens.colorButtonSecondaryBgHover : FigmaTokens.colorButtonSecondaryBgDefault,
      AppButtonVariant.inverse => active ? FigmaTokens.colorButtonInverseBgHover : FigmaTokens.colorButtonInverseBgDefault,
      AppButtonVariant.text => Colors.transparent,
    };
  }
  Color _foreground(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return AppColors.textPrimary;
    return switch (variant) {
      AppButtonVariant.primary => FigmaTokens.colorButtonText,
      AppButtonVariant.secondary => FigmaTokens.colorButtonSecondaryText,
      AppButtonVariant.inverse => FigmaTokens.colorButtonInverseText,
      AppButtonVariant.text => FigmaTokens.colorTextSecondary,
    };
  }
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
          backgroundColor: WidgetStateProperty.resolveWith(_background),
          foregroundColor: WidgetStateProperty.resolveWith(_foreground),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          textStyle: WidgetStatePropertyAll(Theme.of(context).textTheme.labelLarge),
          minimumSize: const WidgetStatePropertyAll(Size(0, AppControlSize.buttonHeight)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(
            horizontal: AppControlSize.buttonPaddingH, vertical: AppControlSize.buttonPaddingV)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control))),
          side: WidgetStateProperty.resolveWith((states) => BorderSide(
            color: states.contains(WidgetState.focused) ? FigmaTokens.colorBorderFocus : Colors.transparent,
            width: AppStroke.input)),
          elevation: const WidgetStatePropertyAll(0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          animationDuration: const Duration(milliseconds: 150),
        ),
        child: isLoading ? Semantics(
          liveRegion: true, label: 'Загрузка: $label',
          child: ExcludeSemantics(child: Stack(alignment: Alignment.center, children: [
            Opacity(opacity: 0, child: Text(label, textAlign: TextAlign.center)),
            const SizedBox(width: AppSpacing.ml, height: AppSpacing.ml,
              child: CircularProgressIndicator(strokeWidth: AppStroke.input, color: AppColors.textPrimary)),
          ])),
        ) : Text(label, textAlign: TextAlign.center),
      ),
    ),
  );
}
