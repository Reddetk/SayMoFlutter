import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Инварианты между снапшотом дизайна и файлами ассетов.
///
/// Манифест `design/figma/derived/components.json` — единственный источник
/// правды: если иконка в нём есть, файл обязан быть; если файл лежит в наборе
/// иконок, он обязан быть в манифесте.
///
/// Сами SVG с 2026-11-22 живут в отдельном проекте `saymo_design`, поэтому
/// корень переопределяется `SAYMO_DESIGN_ASSETS`; по умолчанию — соседний
/// каталог. CI приложения обязан чекаутить оба репозитория.
void main() {
  final manifestFile = File('design/figma/derived/components.json');
  final docsFile = File('docs/design_inventory.md');
  final iconsRoot = Platform.environment['SAYMO_DESIGN_ASSETS'] ??
      '../saymo_design/assets/icons';
  final iconsDir = Directory(iconsRoot);

  /// Манифест хранит пути вида `assets/icons/x.svg`; на диске они лежат в
  /// пакете, поэтому берём только имя файла.
  File iconFile(String manifestPath) =>
      File('$iconsRoot/${manifestPath.split('/').last}');
  String iconName(String path) => path.replaceAll('\\', '/').split('/').last;

  late Map<String, dynamic> manifest;
  late List<dynamic> components;
  late List<dynamic> sets;
  late List<dynamic> assets;

  setUpAll(() {
    manifest = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    components = manifest['components'] as List<dynamic>;
    sets = manifest['sets'] as List<dynamic>;
    assets = manifest['assets'] as List<dynamic>;
  });

  test('манифест существует и покрывает дизайн', () {
    expect(manifestFile.existsSync(), isTrue,
        reason: 'нет design/figma/derived/components.json — запусти tooling');
    expect(manifest['schemaVersion'], 1);
    expect(components.length, greaterThanOrEqualTo(100));
    expect(sets.length, greaterThanOrEqualTo(25));
  });

  test('набор иконок пакета доступен', () {
    expect(iconsDir.existsSync(), isTrue,
        reason: 'нет каталога $iconsRoot — проверь path-зависимость saymo_design');
  });

  test('у каждого компонента есть имя, id и классификация', () {
    for (final c in components.cast<Map<String, dynamic>>()) {
      expect(c['id'], isA<String>(), reason: 'у компонента нет id');
      expect((c['name'] as String).trim(), isNotEmpty);
      expect(
        ['icon', 'control', 'illustration', 'unknown'],
        contains(c['kind']),
        reason: '${c['name']}: неизвестный kind ${c['kind']}',
      );
    }
  });

  test('каждая иконка из манифеста имеет SVG-файл', () {
    final icons = components
        .cast<Map<String, dynamic>>()
        .where((c) => c['kind'] == 'icon' && c['asset'] != null);
    expect(icons, isNotEmpty, reason: 'ни одной иконки не найдено');

    for (final icon in icons) {
      final path = icon['asset'] as String;
      final file = iconFile(path);
      expect(file.existsSync(), isTrue, reason: '${icon['name']}: нет $path');
      expect(file.lengthSync(), greaterThan(80), reason: '$path: пустой');
    }
  });

  test('каждый SVG — валидный вектор без служебной рамки Figma', () {
    final generated = assets
        .cast<Map<String, dynamic>>()
        .where((a) => a['source'] == 'component')
        .map((a) => iconName(a['file'] as String))
        .toSet();

    final files = iconsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'))
        .toList();
    expect(files, isNotEmpty);

    for (final file in files) {
      final svg = file.readAsStringSync();
      expect(svg, contains('<svg'), reason: '${file.path}: не SVG');
      expect(svg, contains('viewBox'), reason: '${file.path}: нет viewBox');
      expect(svg.contains('#9747FF'), isFalse,
          reason: '${file.path}: осталась рамка набора компонентов');
      // Бренд-ассеты и вычищенные вручную файлы могут быть многоцветными.
      if (generated.contains(iconName(file.path))) {
        expect(svg.contains('currentColor'), isTrue,
            reason: '${file.path}: цвет не приведён к currentColor — иконка не перекрашивается');
      }
    }
  });

  test('в наборе иконок нет файлов вне манифеста', () {
    final declared = assets
        .cast<Map<String, dynamic>>()
        .map((a) => iconName(a['file'] as String))
        .toSet();

    final onDisk = iconsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'))
        .map((f) => iconName(f.path))
        .toSet();

    expect(onDisk.difference(declared), isEmpty,
        reason: 'файлы без записи в манифесте');
    expect(declared.difference(onDisk), isEmpty,
        reason: 'манифест ссылается на отсутствующие файлы');
  });

  test('документ инвентаризации упоминает каждый набор компонентов', () {
    expect(docsFile.existsSync(), isTrue,
        reason: 'нет docs/design_inventory.md');
    final text = docsFile.readAsStringSync();
    for (final s in sets.cast<Map<String, dynamic>>()) {
      expect(text, contains(s['name'] as String),
          reason: 'набор ${s['name']} не описан');
    }
  });
}
