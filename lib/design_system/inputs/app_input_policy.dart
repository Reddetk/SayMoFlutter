// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';

/// The two input components the file actually contains. They differ by 3 px and
/// 2 px of padding, which is visible next to each other, so both are reproduced
/// instead of averaging them into one.
///
/// `email` — `Input/Email` (frame 227:1974): 290x54, padding 15/30.
/// `standard` — `Input/Default` (frame 229:2624): 290x57, padding 16/32.
enum AppInputKind { email, standard }

abstract final class AppInputPolicy {
  static EdgeInsets paddingFor(AppInputKind kind) => switch (kind) {
    AppInputKind.email => const EdgeInsets.symmetric(
        horizontal: AppControlSize.inputPaddingH,
        vertical: AppControlSize.inputPaddingV),
    AppInputKind.standard => const EdgeInsets.symmetric(
        horizontal: AppControlSize.inputPaddingStandardH,
        vertical: AppControlSize.inputPaddingStandardV),
  };

  static double heightFor(AppInputKind kind) => switch (kind) {
    AppInputKind.email => AppControlSize.inputHeight,
    AppInputKind.standard => AppControlSize.inputHeightStandard,
  };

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
  static BoxDecoration decoration({required bool focused, bool error = false}) =>
      BoxDecoration(
        color: FigmaTokens.colorBackgroundSurfaceRaised,
        borderRadius: BorderRadius.circular(FigmaTokens.radiusMd),
        border: error
            ? Border.all(
                color: FigmaTokens.colorBorderError,
                width: AppStroke.input,
                strokeAlign: BorderSide.strokeAlignCenter,
              )
            : focused
                ? Border.all(
                    color: FigmaTokens.colorBorderFocus,
                    width: AppStroke.input,
                    strokeAlign: BorderSide.strokeAlignCenter,
                  )
                : null,
      );
}
