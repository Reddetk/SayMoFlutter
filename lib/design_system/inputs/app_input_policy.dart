// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';

/// The three input components the file actually contains. They differ by
/// geometry and typography, which is visible next to each other, so all three
/// are reproduced instead of averaging them into one.
///
/// `email` — `Input/Email` (component set 229:2272): 289x54, padding 15/30,
/// Inter 18/24 Semi Bold, tracking 0.2.
/// `standard` — `Input/Default` (602:1104): 290x57, padding 16/32,
/// Inter 18/25.2 Bold, tracking 0 (the component sets line-height to 140%).
/// `settings` — `Input/Settings` on the personal card (602:1002): a 272x51
/// rounded field, 32 px side padding, value left.
/// `settingsCentered` — the program card (509:3081): a square 268x52 field
/// with no padding and a centred value.
enum AppInputKind { email, standard, settings, settingsCentered }

abstract final class AppInputPolicy {
  static EdgeInsets paddingFor(AppInputKind kind) => switch (kind) {
    AppInputKind.email => const EdgeInsets.symmetric(
        horizontal: AppControlSize.inputPaddingH,
        vertical: AppControlSize.inputPaddingV),
    AppInputKind.standard => const EdgeInsets.symmetric(
        horizontal: AppControlSize.inputPaddingStandardH,
        vertical: AppControlSize.inputPaddingStandardV),
    // Personal card: the value starts 32 px from the field edge (602:978).
    // No vertical inset: the 51 px box centres the 22.4 line by itself.
    AppInputKind.settings => const EdgeInsets.symmetric(
        horizontal: AppControlSize.inputPaddingStandardH),
    // Program card: the value is centred with no inset (509:3082).
    AppInputKind.settingsCentered => EdgeInsets.zero,
  };

  static double heightFor(AppInputKind kind) => switch (kind) {
    AppInputKind.email => AppControlSize.inputHeight,
    AppInputKind.standard => AppControlSize.inputHeightStandard,
    AppInputKind.settings => AppControlSize.inputHeightSettings,
    AppInputKind.settingsCentered => AppControlSize.inputHeightSettingsCentered,
  };

  static TextAlign textAlignFor(AppInputKind kind) => switch (kind) {
    AppInputKind.settingsCentered => TextAlign.center,
    _ => TextAlign.start,
  };

  /// Only the settings frames are fixed-height boxes (51/52) with a centred
  /// line; the auth fields keep a minimum height and grow with the text scale.
  static bool isFixedHeight(AppInputKind kind) =>
      kind == AppInputKind.settings || kind == AppInputKind.settingsCentered;

  /// Value and hint typography of the component. Both Inter components set the
  /// line height to 140% of the size (25.2 for 18, 22.4 for 16), so the ratio
  /// stays here with the node reference instead of in a screen.
  static TextStyle typography(AppInputKind kind, {required Color color}) =>
      switch (kind) {
        AppInputKind.email => AppTypography.label.copyWith(color: color),
        AppInputKind.standard => AppTypography.label.copyWith(
            color: color,
            fontWeight: AppTypography.bold,
            height: 1.4,
            letterSpacing: FigmaTokens.letterSpacingNormal),
        AppInputKind.settings || AppInputKind.settingsCentered =>
          AppTypography.inputSettings.copyWith(color: color),
      };

  /// Personal card fields are 16-radius boxes (602:1002); the program field is
  /// a square 268x52 frame (509:3081, radius 0).
  static double radiusFor(AppInputKind kind) => switch (kind) {
    AppInputKind.settingsCentered => 0,
    _ => FigmaTokens.radiusMd,
  };

  /// `Input/Email → Filled` (229:2269) paints the value with `text/secondary`;
  /// the error variant (465:6107) paints both value and message with
  /// `text/error`. Settings fields keep `text/primary` (602:978, 509:3082).
  static Color valueColor(AppInputKind kind, {required bool error}) => error
      ? FigmaTokens.colorTextError
      : kind == AppInputKind.settings || kind == AppInputKind.settingsCentered
          ? FigmaTokens.colorTextPrimary
          : FigmaTokens.colorTextSecondary;

  /// Kept for callers that do not care about the variant (tests, policy checks).
  static const padding = EdgeInsets.symmetric(
    horizontal: AppControlSize.inputPaddingH,
    vertical: AppControlSize.inputPaddingV,
  );
  static const minimumHeight = AppControlSize.inputHeight;

  /// Gap between the field and its error text (frame 227:2013: 8).
  static const errorGap = FigmaTokens.spacing2;

  /// Frame 227:2013: an error keeps the 2 px error outline even when focused,
  /// because the design has no "focused + error" variant and error must not
  /// disappear on tap.
  ///
  /// The stroke is painted inside the box: the Figma nodes set
  /// `strokeAlign: INSIDE` (227:2149 Active, 465:6106 Error), while a centred
  /// Flutter border grows half a pixel outside and makes the field look larger.
  static BoxDecoration decoration({required bool focused, bool error = false,
      double radius = FigmaTokens.radiusMd}) =>
      BoxDecoration(
        color: FigmaTokens.colorBackgroundSurfaceRaised,
        borderRadius: BorderRadius.circular(radius),
        border: error
            ? Border.all(
                color: FigmaTokens.colorBorderError,
                width: AppStroke.input,
                strokeAlign: BorderSide.strokeAlignInside,
              )
            : focused
                ? Border.all(
                    color: FigmaTokens.colorBorderFocus,
                    width: AppStroke.input,
                    strokeAlign: BorderSide.strokeAlignInside,
                  )
                : null,
      );
}
