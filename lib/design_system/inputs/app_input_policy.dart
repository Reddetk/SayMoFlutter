// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';

/// Visual information from the supplied Input/Default export, corrected by
/// frame 227:1974 (input 290x54, padding 15/30).
abstract final class AppInputPolicy {
  static const padding = EdgeInsets.symmetric(
    horizontal: AppControlSize.inputPaddingH,
    vertical: AppControlSize.inputPaddingV,
  );
  static const minimumHeight = AppControlSize.inputHeight;

  static BoxDecoration decoration({required bool focused}) => BoxDecoration(
    color: FigmaTokens.colorBackgroundSurfaceRaised,
    borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
    border: focused ? Border.all(
      color: FigmaTokens.colorBorderFocus,
      width: AppStroke.input,
      strokeAlign: BorderSide.strokeAlignCenter,
    ) : null,
  );
}
