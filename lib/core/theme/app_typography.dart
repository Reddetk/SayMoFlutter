import 'package:flutter/painting.dart';
import 'figma_tokens.dart';

/// AppTheme resolves the named font families through google_fonts.
abstract final class AppTypography {
  static const inter = 'Inter';
  static const onest = 'Onest';
  // Measured Launch subtitle line height, not an exported variable.
  static const launchSubtitleLineHeight = 22.4;
  static FontWeight _weight(double value) => FontWeight.values.firstWhere((w) => w.value == value);
  static final regular = _weight(FigmaTokens.fontWeightRegular);
  static final medium = _weight(FigmaTokens.fontWeightMedium);
  static final semibold = _weight(FigmaTokens.fontWeightSemibold);
  static final bold = _weight(FigmaTokens.fontWeightBold);
  static final display = TextStyle(fontFamily: inter,
    fontSize: FigmaTokens.fontSizeDisplay,
    height: FigmaTokens.lineHeightDisplay / FigmaTokens.fontSizeDisplay,
    fontWeight: bold, letterSpacing: FigmaTokens.letterSpacingTight);
  static final headingH1 = TextStyle(fontFamily: onest,
    fontSize: FigmaTokens.fontSizeH1,
    height: FigmaTokens.lineHeightH1 / FigmaTokens.fontSizeH1,
    fontWeight: bold, letterSpacing: FigmaTokens.letterSpacingNormal);
  static final headingH2 = TextStyle(fontFamily: onest,
    fontSize: FigmaTokens.fontSizeH2,
    height: FigmaTokens.lineHeightH2 / FigmaTokens.fontSizeH2,
    fontWeight: bold, letterSpacing: FigmaTokens.letterSpacingTight);
  static final headingH3 = TextStyle(fontFamily: inter,
    fontSize: FigmaTokens.fontSizeH3,
    height: FigmaTokens.lineHeightH3 / FigmaTokens.fontSizeH3,
    fontWeight: bold, letterSpacing: FigmaTokens.letterSpacingTight);
  static final label = TextStyle(fontFamily: inter,
    fontSize: FigmaTokens.fontSizeButton,
    height: FigmaTokens.lineHeightButton / FigmaTokens.fontSizeButton,
    fontWeight: semibold, letterSpacing: FigmaTokens.letterSpacingWide);
  static final labelMedium = TextStyle(fontFamily: inter,
    fontSize: FigmaTokens.fontSizeBody,
    height: launchSubtitleLineHeight / FigmaTokens.fontSizeBody,
    fontWeight: medium, letterSpacing: FigmaTokens.letterSpacingNormal);
  static final body = TextStyle(fontFamily: inter,
    fontSize: FigmaTokens.fontSizeBody,
    height: FigmaTokens.lineHeightBody / FigmaTokens.fontSizeBody,
    fontWeight: regular, letterSpacing: FigmaTokens.letterSpacingNormal);
}
