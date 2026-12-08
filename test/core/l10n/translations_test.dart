import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> _keys(Map<String, dynamic> json, [String prefix = '']) => {
  for (final MapEntry(:key, :value) in json.entries)
    if (value is Map<String, dynamic>)
      ..._keys(value, '$prefix$key.')
    else
      '$prefix$key',
};

Map<String, dynamic> _load(String code) =>
    jsonDecode(File('assets/translations/$code.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('en and bn have identical key sets', () {
    final en = _keys(_load('en'));
    final bn = _keys(_load('bn'));
    expect(en.difference(bn), isEmpty, reason: 'missing in bn');
    expect(bn.difference(en), isEmpty, reason: 'missing in en');
  });

  test('no translation is empty', () {
    for (final code in ['en', 'bn']) {
      void check(Map<String, dynamic> m) {
        for (final v in m.values) {
          if (v is Map<String, dynamic>) {
            check(v);
          } else {
            expect((v as String).trim(), isNotEmpty);
          }
        }
      }

      check(_load(code));
    }
  });
}
