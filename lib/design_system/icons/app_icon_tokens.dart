import 'package:flutter/painting.dart';
import '../../core/theme/figma_tokens.dart';

/// Two chevrons exist in the file: auth frames draw 2 px (227:1974), settings
/// and tutorial frames draw 3 px (268:3146, 485:6999).
enum AppIconKind { menu, close, chevronLeft, chevronLeftThin }
enum AppIconTone { primary, secondary, inverse, error }

/// Measured frames from the supplied SVG and previous layout, NOT Variables.
abstract final class AppIconTokens {
  static const frameHeight = 44.0;
  static const frameWidth = 44.0;
  static const chevronFrameWidth = 42.0;
  static double width(AppIconKind kind) => switch (kind) {
    AppIconKind.chevronLeft || AppIconKind.chevronLeftThin => chevronFrameWidth,
    _ => frameWidth,
  };
  static String asset(AppIconKind kind) => switch (kind) {
    AppIconKind.menu => 'assets/icons/linear_menu.svg',
    AppIconKind.close => 'assets/icons/linear_close.svg',
    AppIconKind.chevronLeft => 'assets/icons/linear_chevron_left.svg',
    AppIconKind.chevronLeftThin => 'assets/icons/linear_chevron_left_thin.svg',
  };
  static Color color(AppIconTone tone) => switch (tone) {
    AppIconTone.primary => FigmaTokens.colorTextPrimary,
    AppIconTone.secondary => FigmaTokens.colorTextSecondary,
    AppIconTone.inverse => FigmaTokens.colorTextInverse,
    AppIconTone.error => FigmaTokens.colorTextError,
  };
}
