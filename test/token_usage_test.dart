import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Design literals are not allowed in atoms, molecules and screens: every
/// color, font size, weight and spacing must come from the token layer
/// (`lib/core/theme/`). `design/figma/tools/token_check.mjs` reports the same
/// findings for humans; this test is the gate that runs with `flutter test`.
///
/// Measured geometry from a frame (a 289 px field, a 154 px offset) is not a
/// token and is allowed, but only when the file cites the frame.
const _root = String.fromEnvironment('LIBROOT', defaultValue: 'lib');
const _tokensPath = String.fromEnvironment('TOKENS',
    defaultValue: 'lib/core/theme/figma_tokens.dart');

/// Numeric tokens that may never be written as a bare EdgeInsets or radius.
Set<double> _tokenNumbers() {
  final source = File(_tokensPath).readAsStringSync();
  final values = <double>{};
  for (final match in RegExp(r'static const double \w+ = (-?[\d.]+);').allMatches(source)) {
    values.add(double.parse(match.group(1)!));
  }
  return values;
}

List<File> _dartFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'))
    .toList();

/// `Colors.transparent` means "no paint", it is not a palette entry.
bool _allowed(string) => string == 'Colors.transparent';

void main() {
  test('spacing tokens are never written as SizedBox or gap literals', () {
    final spacing = <double>{};
    for (final match in RegExp(r'static const double spacing\d+ = ([\d.]+);')
        .allMatches(File(_tokensPath).readAsStringSync())) {
      spacing.add(double.parse(match.group(1)!));
    }
    expect(spacing, isNotEmpty);

    final files = [
      ..._dartFiles('$_root/design_system'),
      ..._dartFiles('$_root/features'),
    ];
    final violations = <String>[];
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        for (final pattern in [
          RegExp(r'SizedBox\(\s*(?:height|width):\s*([\d.]+)'),
          RegExp(r'SizedBox\.square\(\s*size:\s*([\d.]+)'),
          RegExp(r'\b(?:spacing|runSpacing|gap):\s*([\d.]+)'),
        ]) {
          for (final match in pattern.allMatches(line)) {
            final value = double.parse(match.group(1)!);
            if (spacing.contains(value)) {
              violations.add('${file.path}:${i + 1}  ${match.group(0)} is a '
                  'spacing token; use AppSpacing');
            }
          }
        }
      }
    }
    expect(violations, isEmpty, reason: 'spacing literals found:\n${violations.join('\n')}');
  });

  test('no design literal bypasses the token layer', () {
    final numbers = _tokenNumbers();
    final roots = [_root, '$_root/core/theme'].map((p) => p).toList();
    final files = [
      ..._dartFiles('$_root/design_system'),
      ..._dartFiles('$_root/features'),
    ];
    expect(files, isNotEmpty, reason: 'no Dart files under ${roots.first}');

    final violations = <String>[];
    void report(File file, int line, String problem) =>
        violations.add('${file.path}:$line  $problem');

    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final no = i + 1;

        for (final match in RegExp(r'Color\(0x[0-9A-Fa-f]{8}\)').allMatches(line)) {
          report(file, no, '${match.group(0)} is a raw color; use FigmaTokens/AppColors');
        }
        for (final match in RegExp(r'\bColors\.\w+').allMatches(line)) {
          if (!_allowed(match.group(0)!)) {
            report(file, no, '${match.group(0)} bypasses the token layer');
          }
        }
        for (final match in RegExp(r'fontSize:\s*[\d.]+').allMatches(line)) {
          report(file, no, '${match.group(0)} is a hardcoded type size; use AppTypography');
        }
        for (final match in RegExp(r'fontWeight:\s*FontWeight\.w\d+').allMatches(line)) {
          report(file, no, '${match.group(0)} bypasses the weight tokens');
        }
        for (final match in RegExp(r"fontFamily:\s*'([^']+)'").allMatches(line)) {
          final family = match.group(1)!;
          if (family != 'Inter' && family != 'Onest') {
            report(file, no, 'font family $family is not exported by Figma');
          }
        }
        for (final match in RegExp(r'letterSpacing:\s*-?[\d.]+').allMatches(line)) {
          report(file, no, '${match.group(0)} is a hardcoded tracking; use AppTypography');
        }
        for (final match
            in RegExp(r'EdgeInsets\.(all|only|symmetric|fromLTRB)\(([^)]*)\)').allMatches(line)) {
          for (final number in RegExp(r'(?:^|[:,]\s*)([\d.]+)\b').allMatches(match.group(2)!)) {
            final value = double.parse(number.group(1)!);
            if (numbers.contains(value)) {
              report(file, no, 'EdgeInsets $value is a Figma spacing token; use AppSpacing');
            }
          }
        }
        final radius = RegExp(r'BorderRadius\.circular\(\s*([\d.]+)').firstMatch(line);
        if (radius != null && numbers.contains(double.parse(radius.group(1)!))) {
          report(file, no, 'radius ${radius.group(1)} is a Figma radius token; use AppRadius');
        }
      }
    }

    expect(violations, isEmpty, reason: 'design literals found:\n${violations.join('\n')}');
  });
}
