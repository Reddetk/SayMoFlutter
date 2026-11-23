import 'package:flutter/widgets.dart';

import 'test_environment.dart';

/// One switch for the app's ambient motion.
///
/// "Ambient" means animations that never end on their own: the route's dash
/// drift and the breathing halo. They make `pumpAndSettle` impossible, and most
/// widget tests in this repo settle, so under `flutter test` the widgets render
/// the static design. A test that checks the motion itself sets
/// [debugForceAmbient].
///
/// Motion is also off when the platform asks for reduced motion.
abstract final class AppMotion {
  /// Set by motion tests only; null restores the default.
  static bool? debugForceAmbient;

  static bool get ambient => debugForceAmbient ?? !runningInFlutterTest;

  static bool enabled(BuildContext context) =>
      ambient && !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
}
