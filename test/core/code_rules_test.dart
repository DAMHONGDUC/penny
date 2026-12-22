import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The owner's code rules, checked over lib/: no Vietnamese written in code, comments of at most two lines,
/// no title in all caps, and every log line tagged feature/flow/action.
void main() {
  final RegExp vietnamese = RegExp('[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđĐ]', caseSensitive: false);
  final List<File> sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((File f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart') && !f.path.startsWith('lib/l10n/'))
      .toList();

  test('no Vietnamese in code or comments outside the arb files and VietnameseText', () {
    final List<String> found = <String>[
      for (final File file in sources)
        if (!file.path.endsWith('core/constants/vietnamese_text.dart'))
          for (final (int index, String line) in file.readAsLinesSync().indexed)
            if (vietnamese.hasMatch(line)) '${file.path}:${index + 1}',
    ];

    expect(found, isEmpty);
  });

  test('every comment block is at most two lines', () {
    final List<String> found = <String>[];
    for (final File file in sources) {
      int run = 0;
      for (final (int index, String line) in <String>[...file.readAsLinesSync(), ''].indexed) {
        if (line.trimLeft().startsWith('//')) {
          run++;
        } else {
          if (run > 2) found.add('${file.path}:${index - run + 1}');
          run = 0;
        }
      }
    }

    expect(found, isEmpty);
  });

  test('every log names its flow and action as flow/action', () {
    final RegExp call = RegExp(r'AppLogger\.(?:info|special|warning|error)\(\s*(?:LogFlow\.\w+|flow)\s*,\s*([^,)]+)');
    final RegExp step = RegExp(r"^'[a-z][A-Za-z0-9]*/[a-z$][A-Za-z0-9${}]*'$");
    final List<String> found = <String>[
      for (final File file in sources)
        for (final RegExpMatch match in call.allMatches(file.readAsStringSync()))
          // A choice between two steps: both sides count.
          for (final String part in match[1]!.contains(' ? ') ? match[1]!.split(' ? ').last.split(' : ') : <String>[match[1]!])
            if (!step.hasMatch(part.trim())) '${file.path}: $part',
    ];

    expect(found, isEmpty);
  });

  test('no string is all caps, and no code upper-cases one', () {
    final RegExp capsRun = RegExp('[A-ZÀ-Ỹ]{3}');
    final List<String> found = <String>[
      for (final String lang in <String>['vi', 'en'])
        for (final MapEntry<String, dynamic> entry in (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>).entries)
          if (!entry.key.startsWith('@') && entry.value is String)
            if (_withoutPlaceholders(entry.value as String) case final String text when capsRun.hasMatch(text) && text == text.toUpperCase()) '$lang ${entry.key}',
      for (final File file in sources)
        for (final (int index, String line) in file.readAsLinesSync().indexed)
          if (line.contains('l10n.') && line.contains('.toUpperCase()')) '${file.path}:${index + 1}',
    ];

    expect(found, isEmpty);
  });
}

String _withoutPlaceholders(String text) => text.replaceAll(RegExp(r'\{[^}]*\}'), '');
