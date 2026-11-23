// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../foundation/app_control_state.dart';

enum AppButtonVariant { primary, secondary, inverse, text, dark }

abstract final class AppButtonPolicy {
  // Existing implementation timing; not an exported Figma variable.
  static const transitionDuration = Duration(milliseconds: 150);

  static ({Color background, Color foreground}) palette(
      AppButtonVariant variant, AppControlState state) {
    if (state.blocked) {
      return (background: variant == AppButtonVariant.text
          ? Colors.transparent : FigmaTokens.colorBackgroundDisabled,
        foreground: FigmaTokens.colorTextPrimary);
    }
    final active = state.highlighted;
    return switch (variant) {
      AppButtonVariant.primary => (
        background: active ? FigmaTokens.colorButtonBgHover : FigmaTokens.colorButtonBgDefault,
        foreground: FigmaTokens.colorButtonText),
      AppButtonVariant.secondary => (
        background: active ? FigmaTokens.colorButtonSecondaryBgHover : FigmaTokens.colorButtonSecondaryBgDefault,
        foreground: FigmaTokens.colorButtonSecondaryText),
      AppButtonVariant.inverse => (
        background: active ? FigmaTokens.colorButtonInverseBgHover : FigmaTokens.colorButtonInverseBgDefault,
        foreground: FigmaTokens.colorButtonInverseText),
      // Subscription / Completed (300:4150) exports a black action.
      AppButtonVariant.dark => (
        background: FigmaTokens.colorTextPrimary,
        foreground: FigmaTokens.colorTextInverse),
      AppButtonVariant.text => (background: Colors.transparent, foreground: FigmaTokens.colorTextSecondary),
    };
  }

  static BorderSide border(AppControlState state) => BorderSide(
    color: state.focused ? FigmaTokens.colorBorderFocus : Colors.transparent,
    width: AppStroke.input,
  );
}
