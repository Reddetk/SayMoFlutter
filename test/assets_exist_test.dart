import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every `assets/...` path written in `lib/` must exist on disk. Asset names are
/// literals in 22 files, so a rename or a typo used to fail only at runtime (a
/// grey box in the app), never in `flutter test`.
void main() {
  test('asset literals point at real files', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

    final missing = <String>[];
    final pattern = RegExp(r"'((?:assets|design)/[^'$\n]+)'");
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final match in pattern.allMatches(lines[i])) {
          final path = match.group(1)!;
          if (!File(path).existsSync()) {
            missing.add('${file.path}:${i + 1}  $path');
          }
        }
      }
    }

    expect(missing, isEmpty, reason: 'asset paths without a file:\n${missing.join('\n')}');
  });
}
