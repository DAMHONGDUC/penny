import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object?> read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  Set<String> keys(Map<String, Object?> arb) => arb.keys.where((String key) => !key.startsWith('@')).toSet();

  test('English has exactly the Vietnamese keys, and every Vietnamese key has a description', () {
    final Map<String, Object?> vi = read('lib/l10n/app_vi.arb');
    final Map<String, Object?> en = read('lib/l10n/app_en.arb');

    expect(keys(en), keys(vi));
    for (final String key in keys(vi)) {
      expect(vi['@$key'], isA<Map<String, Object?>>(), reason: key);
    }
  });

  test('placeholders match between the languages', () {
    final Map<String, Object?> vi = read('lib/l10n/app_vi.arb');
    final Map<String, Object?> en = read('lib/l10n/app_en.arb');
    // A plural case body such as `=0{Today}` follows its selector, so it is not a placeholder.
    final RegExp placeholder = RegExp(r'(?<!\w)\{(\w+)\}');

    for (final String key in keys(vi)) {
      Set<String> names(Object? text) => placeholder.allMatches(text! as String).map((RegExpMatch match) => match.group(1)!).toSet();

      expect(names(en[key]), names(vi[key]), reason: key);
    }
  });
}
