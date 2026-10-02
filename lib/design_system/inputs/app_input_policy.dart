import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';

/// Visual information from the supplied Input/Default export.
abstract final class AppInputPolicy {
  static const padding = EdgeInsets.symmetric(
    horizontal: FigmaTokens.spacing7, vertical: FigmaTokens.spacing4,
  );
  // Derived from the existing Body role and padding, not an exported height.
  static const minimumHeight = FigmaTokens.lineHeightBody + FigmaTokens.spacing4 * 2;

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
