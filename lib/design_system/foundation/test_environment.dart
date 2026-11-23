// Whether the process is `flutter test`.
//
// `dart:io` is unavailable on the web, so the check lives behind a conditional
// import: the app build gets `false`, the test runner gets the real flag.
export 'test_environment_stub.dart'
    if (dart.library.io) 'test_environment_io.dart';
