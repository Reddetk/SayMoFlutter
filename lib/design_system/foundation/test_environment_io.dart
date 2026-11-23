import 'dart:io' show Platform;

/// The test runner sets this variable for the process that runs the tests.
bool get runningInFlutterTest => Platform.environment['FLUTTER_TEST'] == 'true';
