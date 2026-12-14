import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/features/qr/domain/bank_directory.dart';

void main() {
  test('every bank with an app ships its icon', () {
    final List<String> missing = <String>[
      for (final BankApp bank in BankDirectory.all)
        if (bank.logoAsset case final String asset when !File(asset).existsSync()) '${bank.name} (${bank.bin})',
    ];

    expect(missing, isEmpty);
  });

  test('no logo is left over for a bank Penny no longer lists', () {
    final Set<String> listed = <String>{for (final BankApp bank in BankDirectory.all) ?bank.logoAsset};
    final List<String> extra = <String>[
      for (final FileSystemEntity file in Directory(BankDirectory.logoFolder).listSync())
        if (!listed.contains(file.path)) file.path,
    ];

    expect(extra, isEmpty);
  });
}
