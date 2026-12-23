import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A permission text missing in one language would show there in the language of Info.plist.
void main() {
  Set<String> keys(String path, RegExp pattern) =>
      pattern.allMatches(File(path).readAsStringSync()).map((RegExpMatch match) => match.group(1)!).toSet();

  final Set<String> asked = keys('ios/Runner/Info.plist', RegExp(r'<key>(\w+UsageDescription)</key>'));

  for (final String language in <String>['en', 'vi']) {
    test('$language has every permission text of Info.plist', () {
      expect(asked, isNotEmpty);
      expect(keys('ios/Runner/$language.lproj/InfoPlist.strings', RegExp(r'^"(\w+)" = ".+";$', multiLine: true)), asked);
    });
  }
}
