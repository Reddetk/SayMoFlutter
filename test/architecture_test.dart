import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Layers only import downwards: screens -> molecules -> atoms -> tokens.
/// The check walks relative imports, so a package: import cannot hide a
/// violation.
const _lib = String.fromEnvironment('LIBROOT', defaultValue: 'lib');

String _normalize(String path) {
  final parts = <String>[];
  for (final segment in path.replaceAll('\\', '/').split('/')) {
    if (segment == '.' || segment.isEmpty) continue;
    if (segment == '..') {
      if (parts.isNotEmpty) parts.removeLast();
      continue;
    }
    parts.add(segment);
  }
  return parts.join('/');
}

String _layer(String path) {
  final p = _normalize(path);
  // Works for the repo (lib/...) and for a probe tree passed via LIBROOT.
  final libAt = p.indexOf('/lib/');
  final relative = libAt >= 0 ? p.substring(libAt + 1) : p;
  if (relative.startsWith('lib/core/')) return 'theme';
  if (relative.startsWith('lib/design_system/molecules/')) return 'molecule';
  if (relative.startsWith('lib/design_system/')) return 'atom';
  if (relative.startsWith('lib/features/')) return 'feature';
  return 'app';
}

String _feature(String path) => path.replaceAll('\\', '/').split('/').take(3).join('/');

List<String> _dartFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .map((f) => f.path)
    .toList();

void main() {
  test('imports only point down the layer stack', () {
    final files = _dartFiles(_lib);
    expect(files, isNotEmpty);
    final violations = <String>[];

    for (final file in files) {
      final from = _layer(file);
      final source = File(file).readAsStringSync();
      for (final match in RegExp(r'''import\s+['"]([^'"]+)['"]''').allMatches(source)) {
        final target = match.group(1)!;
        if (!target.startsWith('.')) continue;
        final normalized = File('${File(file).parent.path}/$target').path.replaceAll('\\', '/');
        final to = _layer(normalized);
        final illegal =
            (from == 'theme' && to != 'theme') ||
            (from == 'atom' && (to == 'molecule' || to == 'feature')) ||
            (from == 'molecule' && to == 'feature') ||
            (from == 'feature' && to == 'feature' && _feature(file) != _feature(normalized));
        if (illegal) violations.add('$from -> $to: $file imports $normalized');
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('nothing imports the app entry point', () {
    final offenders = <String>[];
    for (final file in _dartFiles(_lib)) {
      if (file.replaceAll('\\', '/').endsWith('lib/main.dart')) continue;
      final source = File(file).readAsStringSync();
      if (RegExp(r'''import\s+['"][^'"]*main\.dart['"]''').hasMatch(source)) {
        offenders.add(file);
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
