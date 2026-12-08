import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Layer rules from CLAUDE.md, enforced on every test run.
void main() {
  Iterable<(String, String)> importsUnder(String dir) sync* {
    final files = Directory(dir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));
    for (final file in files) {
      for (final line in file.readAsLinesSync()) {
        if (line.startsWith('import ')) yield (file.path, line);
      }
    }
  }

  test('presentation never imports the data layer', () {
    final offending = [
      for (final (path, line) in importsUnder(
        'lib/features/notices/presentation',
      ))
        if (line.contains('/data/')) '$path: $line',
    ];
    expect(offending, isEmpty);
  });

  test('domain is pure Dart: no Flutter, Dio, JSON or data imports', () {
    final offending = [
      for (final (path, line) in importsUnder('lib/features/notices/domain'))
        if (line.contains('package:flutter') ||
            line.contains('material_ui') ||
            line.contains('package:dio') ||
            line.contains('json_annotation') ||
            line.contains('dart:convert') ||
            line.contains('/data/') ||
            line.contains('/presentation/'))
          '$path: $line',
    ];
    expect(offending, isEmpty);
  });

  test('only palette.dart contains colour literals', () {
    final offending = [
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        if (!file.path.endsWith('palette.dart') &&
            RegExp(r'Color\(0x').hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offending, isEmpty);
  });
}
