import 'package:flutter/painting.dart';
import '../../core/theme/figma_tokens.dart';
import '../assets/app_assets.dart';

/// Two chevrons exist in the file: auth frames draw 2 px (227:1974), settings
/// and tutorial frames draw 3 px (268:3146, 485:6999).
enum AppIconKind {
  menu,
  close,
  closeSquare,
  chevronLeft,
  chevronLeftThin,
  lightbulb,
  paperClip,
  photo,
}

/// `accent` is the green of `Button/Lightbulb` and `Button/Attach`.
enum AppIconTone { primary, secondary, inverse, error, accent }

/// Measured frames from the supplied SVG and previous layout, NOT Variables.
abstract final class AppIconTokens {
  static const frameHeight = 44.0;
  static const frameWidth = 44.0;
  static const chevronFrameWidth = 42.0;
  static const paperClipFrameWidth = 63.0;
  static double width(AppIconKind kind) => switch (kind) {
    AppIconKind.chevronLeft || AppIconKind.chevronLeftThin => chevronFrameWidth,
    AppIconKind.paperClip => paperClipFrameWidth,
    _ => frameWidth,
  };
  static String asset(AppIconKind kind) => switch (kind) {
    AppIconKind.menu => AppAssets.menu,
    AppIconKind.close => AppAssets.close,
    AppIconKind.closeSquare => AppAssets.closeSquare,
    AppIconKind.chevronLeft => AppAssets.chevronLeft,
    AppIconKind.chevronLeftThin => AppAssets.chevronLeftThin,
    AppIconKind.lightbulb => AppAssets.lightbulb,
    AppIconKind.paperClip => AppAssets.paperClip,
    AppIconKind.photo => AppAssets.photo,
  };
  static Color color(AppIconTone tone) => switch (tone) {
    AppIconTone.primary => FigmaTokens.colorTextPrimary,
    AppIconTone.secondary => FigmaTokens.colorTextSecondary,
    AppIconTone.inverse => FigmaTokens.colorTextInverse,
    AppIconTone.error => FigmaTokens.colorTextError,
    AppIconTone.accent => FigmaTokens.colorButtonBgDefault,
  };
}
