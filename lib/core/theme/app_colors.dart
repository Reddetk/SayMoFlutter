// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'figma_tokens.dart';

abstract final class AppColors {
  static const Color primary = FigmaTokens.colorBrandPrimary;
  static const Color primaryHover = FigmaTokens.colorBrandPrimaryHover;
  static const Color green200 = FigmaTokens.colorGreen200;
  static const Color green300 = FigmaTokens.colorGreen300;
  static const Color background = FigmaTokens.colorBackgroundPrimary;
  static const Color backgroundGradientEnd = FigmaTokens.colorBackgroundSurface;
  static const Color surface = FigmaTokens.colorBackgroundSurfaceRaised;
  static const Color surfaceMuted = FigmaTokens.colorBackgroundSurface;
  static const Color textPrimary = FigmaTokens.colorTextPrimary;
  static const Color textSecondary = FigmaTokens.colorTextSecondary;
  static const Color textOnPrimary = FigmaTokens.colorTextInverse;
  static const Color error = FigmaTokens.colorStateError;
  static const Color disabled = FigmaTokens.colorBackgroundDisabled;
  static const Color disabledDark = FigmaTokens.colorStateLockedHover;
  // Existing measured/derived values, not exported Variables.
  static const Color lessonPath = Color(0xFF333238);
  static const Color scrim = Color(0x80B6B8CD);
}
