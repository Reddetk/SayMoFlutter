import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Contract with the extracted design system package (`../saymo_design`).
/// The app renders screens from the package; it must not keep a second copy of
/// tokens or atoms, otherwise the two drift apart silently.
void main() {
  String read(String path) => File(path).readAsStringSync();

  List<File> dartFiles(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  test('app depends on saymo_design', () {
    expect(read('pubspec.yaml'), contains('saymo_design:'));
  });

  test('design system no longer lives in the app', () {
    expect(Directory('lib/core/theme').existsSync(), isFalse);
    expect(Directory('lib/design_system').existsSync(), isFalse);
    expect(Directory('assets/icons').existsSync(), isFalse);
  });

  test('no app file imports the old design system paths', () {
    final files = [...dartFiles('lib'), ...dartFiles('test')];
    expect(files, isNotEmpty);
    // Built at runtime so this file does not match its own search.
    const oldTokens = 'package:saymo_flutter/core/' 'theme';
    const oldAtoms = 'package:saymo_flutter/design_' 'system';
    for (final file in files) {
      final source = read(file.path);
      expect(source, isNot(contains(oldTokens)),
          reason: '${file.path} still imports tokens from the app');
      expect(source, isNot(contains(oldAtoms)),
          reason: '${file.path} still imports atoms from the app');
    }
  });

  test('screens and tests use the package barrel, not its internals', () {
    // Built at runtime so this file does not match its own search.
    const internals = 'package:saymo_design/' 'src/';
    for (final file in [...dartFiles('lib'), ...dartFiles('test')]) {
      expect(read(file.path), isNot(contains(internals)),
          reason: '${file.path} reaches into the package internals');
    }
  });
}
