import 'package:flutter/painting.dart';

/// Measured glass values from frame 660:1634; not Figma variables, so they live
/// beside the other measured geometry instead of in `FigmaTokens`.
abstract final class AppGlass {
  /// #618599 at 35%.
  static const barColor = Color(0x59618599);
  static const blur = 4.0;
  static const radius = 16.0;
}
