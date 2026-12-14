import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Owner's rule: nothing hovers. No card, button, bar or lifted row casts a shadow; a hairline sets a surface apart.
void main() {
  test('no widget in lib draws a shadow or an elevation', () {
    final RegExp shadow = RegExp(r'BoxShadow\(|boxShadow:|shadowColor:|elevation: *[1-9]');
    final List<String> found = <String>[
      for (final FileSystemEntity file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'))
          for (final (int index, String line) in file.readAsLinesSync().indexed)
            if (shadow.hasMatch(line)) '${file.path}:${index + 1}: ${line.trim()}',
    ];

    expect(found, isEmpty);
  });
}
