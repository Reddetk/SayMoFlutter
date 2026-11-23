import 'figma_tokens.dart';

abstract final class AppSpacing {
  static const double xxs = FigmaTokens.spacing1;
  static const double xs = FigmaTokens.spacing2;
  static const double sm = FigmaTokens.spacing3;
  static const double md = FigmaTokens.spacing4;
  static const double ml = FigmaTokens.spacing5;
  static const double lg = FigmaTokens.spacing6;
  static const double xl = FigmaTokens.spacing7;
  static const double xxxl = FigmaTokens.spacing8;
  static const double s96 = FigmaTokens.spacing9;
  static const double s128 = FigmaTokens.spacing10;
  static const double s256 = FigmaTokens.spacing11;
}
abstract final class AppRadius {
  static const double sm = FigmaTokens.radiusSm;
  static const double md = FigmaTokens.radiusMd;
  static const double lg = FigmaTokens.radiusLg;
  static const double full = FigmaTokens.radiusFull;
  static const double control = md;
  static const double block = lg;
  static const double pill = full;
  // Price plate of Settings / Subscription (616:1337), measured 14.
  static const double pricePill = 14;
  // Plan cards of Card/Subscription (268:3994) and their price block.
  static const double planCard = 14;
}
/// Measured component dimensions, separate from Variables.
abstract final class AppControlSize {
  static const double buttonHeight = 56;
  static const double buttonPaddingH = AppSpacing.xl;
  static const double buttonPaddingV = AppSpacing.md;
  static const double inputHeight = 54;
  static const double inputPaddingH = 30;
  static const double inputPaddingV = 15;
  // Input/Default (frame 229:2624) is a different component: 57 high, 16/32.
  static const double inputHeightStandard = 57;
  static const double inputPaddingStandardH = 32;
  static const double inputPaddingStandardV = 16;
  // Input/Settings (602:993): the 268x51 white field of the accent card.
  static const double inputHeightSettings = 51;
  // The program card's field (509:3081) is 52 high (its field box is 2 px
  // taller than the personal card's).
  static const double inputHeightSettingsCentered = 52;
  /// Settings header block: a 64 px back circle and the wordmark beside it.
  static const double headerHeight = 64;
  static const double lessonCircle = 68;
  static const double lessonCircleActive = 193;
  /// Plan card price block: 32 px title, 10 px gap, 24 px rouble line.
  static const double planPriceGap = 10;
}
abstract final class AppStroke {
  static const double thin = 1;
  static const double input = 2;
  static const double icon = 3;
}
