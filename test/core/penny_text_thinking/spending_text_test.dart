import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/penny_text_thinking/penny_text_thinking.dart';

void main() {
  // A Wednesday.
  final DateTime now = DateTime(2026, 12, 23, 14, 30);

  List<SpendingEntry> read(String text) => SpendingText.entries(text, now);
  SpendingEntry one(String text) => read(text).single;
  String day(String text) => one(text).at.toIso8601String().substring(0, 10);

  group('amounts', () {
    const Map<String, int?> cases = <String, int?>{
      'cà phê 45k': 45000,
      'cà phê 45 nghìn': 45000,
      'ca phe 45 ngan': 45000,
      'cà phê 45,5k': 45500,
      'áo 1tr2': 1200000,
      'áo 1tr25': 1250000,
      'áo 1tr 200k': 1200000,
      'áo 1,5tr': 1500000,
      'áo 1 triệu 2': 1200000,
      'tiền nhà 2 triệu rưỡi': 2500000,
      'mua 1 triệu 2 cái áo': 1000000,
      'phở 45.000': 45000,
      'phở 45,000đ': 45000,
      'phở 45000': 45000,
      'laptop 21.500.000 đ': 21500000,
      'tiền học 5 trăm nghìn': 500000,
      'quà 2 trăm rưỡi': 250000,
      'kẹo 500đ': 500,
      'phở 45': null,
      'mua 2 ly cà phê': null,
      'gọi 0912345678': null,
      'ăn trưa': null,
      'nhà 5000 triệu': null,
    };

    for (final MapEntry<String, int?> entry in cases.entries) {
      test(entry.key, () => expect(one(entry.key).amount, entry.value));
    }
  });

  group('days', () {
    const Map<String, String> cases = <String, String>{
      'phở 45k': '2026-12-23',
      'hôm qua phở 45k': '2026-12-22',
      'phở 45k hom kia': '2026-12-21',
      'phở tối qua 45k': '2026-12-22',
      'phở thứ 2 45k': '2026-12-21',
      'pho thu 2 45k': '2026-12-21',
      'phở thứ tư 45k': '2026-12-23',
      'phở thứ 6 45k': '2026-12-18',
      'phở thứ 2 tuần trước 45k': '2026-12-14',
      'phở chủ nhật 45k': '2026-12-20',
      'phở 20/12 45k': '2026-12-20',
      'phở 45k 25/12': '2025-12-25',
      'phở 20/11/2025 45k': '2025-11-20',
      'phở ngày 20 45k': '2026-12-20',
      'phở ngày 28 45k': '2026-11-28',
      'phở 20 tháng 11 45k': '2026-11-20',
      'phở 31/02 45k': '2026-12-23',
    };

    for (final MapEntry<String, String> entry in cases.entries) {
      test(entry.key, () => expect(day(entry.key), entry.value));
    }

    test('"thu" before an amount is money in, not a weekday', () {
      for (final String text in <String>['thu 2 triệu', 'thu 5 trăm nghìn', 'thu 45.000', 'Thu từ khách 300k', 'thu 5,5tr']) {
        expect(one(text).isIncome, isTrue, reason: text);
        expect(day(text), '2026-12-23', reason: text);
      }
    });

    test('an hour is kept, and nothing lands in the future', () {
      expect(one('phở 45k lúc 7h30').at, DateTime(2026, 12, 23, 7, 30));
      expect(one('phở 45k hôm qua 19:15').at, DateTime(2026, 12, 22, 19, 15));
      expect(one('phở 45k lúc 22h').at, now);
    });
  });

  group('in or out', () {
    const Map<String, bool> cases = <String, bool>{
      'cà phê 45k': false,
      'lương tháng này 20tr': true,
      'nhận lương 20tr': true,
      'trả lương nhân viên 5tr': false,
      'bán xe đạp 2tr': true,
      'mẹ cho 500k': true,
      'cho mẹ 500k': false,
      '+500k thưởng tết': true,
      '+500k': true,
    };

    for (final MapEntry<String, bool> entry in cases.entries) {
      test(entry.key, () => expect(one(entry.key).isIncome, entry.value));
    }
  });

  group('titles', () {
    const Map<String, String> cases = <String, String>{
      'cà phê sáng 45k': 'Cà phê sáng',
      'hôm qua ăn phở hết 45k': 'Ăn phở',
      '45.000đ grab về nhà': 'Grab về nhà',
      'chi tiền điện 600k': 'Tiền điện',
      'gia sư 500k': 'Gia sư',
      'từ thiện 100k': 'Từ thiện',
      'kham mat 200k': 'Kham mat',
      'phở 45k 20/12': 'Phở',
      '45k': '',
    };

    for (final MapEntry<String, String> entry in cases.entries) {
      test(entry.key, () => expect(one(entry.key).title, entry.value));
    }
  });

  group('several amounts', () {
    List<(String, int?)> pairs(String text) => <(String, int?)>[for (final SpendingEntry e in read(text)) (e.title, e.amount)];

    test('split at commas and "và"', () {
      expect(pairs('ăn sáng 30k, cà phê 25k và gửi xe 5k'), <(String, int?)>[('Ăn sáng', 30000), ('Cà phê', 25000), ('Gửi xe', 5000)]);
    });

    test('with no separator, the title comes before its amount, or after when the amount leads', () {
      expect(pairs('phở 45k cà phê 25k'), <(String, int?)>[('Phở', 45000), ('Cà phê', 25000)]);
      expect(pairs('45k phở 25k cà phê'), <(String, int?)>[('Phở', 45000), ('Cà phê', 25000)]);
    });

    test('a clause with no amount joins the next, and one day covers all', () {
      final List<SpendingEntry> entries = read('hôm qua đi chợ, cá 50k, rau 20.000');

      expect(entries.map((SpendingEntry e) => e.amount), <int>[50000, 20000]);
      expect(entries.map((SpendingEntry e) => e.at.day), <int>[22, 22]);
    });
  });

  test('blank text gives nothing', () => expect(read('  \n '), isEmpty));

  test('only a sentence with a figure or a number word may hold an amount', () {
    for (final String text in <String>['cà phê năm mươi nghìn', 'an pho hai tram', 'coffee fifty thousand', 'xyz 45', 'hai triệu tiền nhà']) {
      expect(SpendingText.mayHoldAmount(text), isTrue, reason: text);
    }
    for (final String text in <String>['aaaa', 'hello', 'cà phê', 'ăn trưa với ba', '!!!']) {
      expect(SpendingText.mayHoldAmount(text), isFalse, reason: text);
    }
  });

  test('features come in by penny_text_thinking.dart alone', () {
    final RegExp inner = RegExp(r'core/penny_text_thinking/(?!penny_text_thinking\.dart)');
    final List<String> found = <String>[
      for (final File file in Directory('lib/features').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') && inner.hasMatch(file.readAsStringSync())) file.path,
    ];

    expect(found, isEmpty);
  });
}
