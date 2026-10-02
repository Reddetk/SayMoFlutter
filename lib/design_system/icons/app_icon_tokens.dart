import 'package:flutter/painting.dart';
import '../../core/theme/figma_tokens.dart';

enum AppIconKind { menu, close, chevronLeft }
enum AppIconTone { primary, secondary, inverse, error }

/// Measured frames from the supplied SVG and previous layout, NOT Variables.
abstract final class AppIconTokens {
  static const frameHeight = 44.0;
  static const frameWidth = 44.0;
  static const chevronFrameWidth = 42.0;
  static double width(AppIconKind kind) => kind == AppIconKind.chevronLeft
      ? chevronFrameWidth : frameWidth;
  static String asset(AppIconKind kind) => switch (kind) {
    AppIconKind.menu => 'assets/icons/linear_menu.svg',
    AppIconKind.close => 'assets/icons/linear_close.svg',
    AppIconKind.chevronLeft => 'assets/icons/linear_chevron_left.svg',
  };
  static Color color(AppIconTone tone) => switch (tone) {
    AppIconTone.primary => FigmaTokens.colorTextPrimary,
    AppIconTone.secondary => FigmaTokens.colorTextSecondary,
    AppIconTone.inverse => FigmaTokens.colorTextInverse,
    AppIconTone.error => FigmaTokens.colorTextError,
  };
}
