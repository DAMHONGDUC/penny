import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/penny_text_thinking/penny_text_thinking.dart';

/// Phrases from the Vietnamese corpora of Duckling (BSD), chrono (MIT) and NeMo (Apache-2.0), put into spending sentences.
/// Licences: assets/licenses/. Phrases about the future are left out: a transaction has already happened.
void main() {
  // A Wednesday.
  final DateTime now = DateTime(2026, 12, 23, 22, 30);

  SpendingEntry one(String text) => SpendingText.entries(text, now).single;

  group('amounts', () {
    const Map<String, int?> cases = <String, int?>{
      // Duckling, Numeral and AmountOfMoney.
      'phở 100K': 100000,
      'nhà 3M': 3000000,
      'nhà 1,2M': 1200000,
      'phở năm nghìn': 5000,
      'phở năm ngàn đồng': 5000,
      'quà hai trăm nghìn': 200000,
      'quà hai trăm ngàn': 200000,
      'áo hai mươi mốt nghìn không trăm mười một': 21011,
      'xe bảy trăm hai mươi mốt nghìn không trăm mười hai': 721012,
      'nhà một tỷ': null,
      'sách mười đô la': null,
      'sách 1000 đô': null,
      r'sách $1000': null,
      // NeMo, cardinal.
      'phở bốn mươi lăm nghìn': 45000,
      'phở bẩy mươi tư nghìn': 74000,
      'quà một trăm lẻ năm nghìn': 105000,
      'quà một trăm linh tư nghìn': 104000,
      'tivi mười hai triệu ba trăm nghìn': 12300000,
      'vé một phẩy hai triệu': 1200000,
      // As people say and type them here.
      'phở năm mươi nghìn': 50000,
      'pho nam muoi nghin': 50000,
      'nhà hai triệu rưỡi': 2500000,
      'mất triệu rưỡi': 1500000,
      'áo triệu hai': 1200000,
      'áo một triệu hai': 1200000,
      'áo một triệu hai trăm': 1200000,
      'áo 1 triệu 2 trăm': 1200000,
      'áo 2 trăm 50 nghìn': 250000,
      'áo hai trăm rưỡi': 250000,
      'áo trăm rưỡi': 150000,
      'áo trăm nghìn': 100000,
      'áo hai trăm': 200000,
      'hai trăm tiền xăng': 200000,
      'phở năm chục': 50000,
      'phở 5 chục': 50000,
      'phở 5 chục nghìn': 50000,
      'trà hai lăm nghìn': 25000,
      'sửa xe hai củ': 2000000,
      'sửa xe hai củ rưỡi': 2500000,
      'nhậu năm lít': 500000,
      'nhậu 2 xị': 200000,
      'cho ba năm trăm nghìn': 500000,
      'mua một triệu hai cái áo': 1000000,
      'phở 45k': 45000,
      'nhà 1 tỷ 200 triệu': null,
    };

    for (final MapEntry<String, int?> entry in cases.entries) {
      test(entry.key, () => expect(one(entry.key).amount, entry.value));
    }
  });

  group('not an amount', () {
    const Map<String, int?> cases = <String, int?>{
      'gọi 0912 345 678': null,
      'gọi +84912345678': null,
      'gọi 19001234 hết 20k': 20000,
      'chuyển stk 123456789 500k': 500000,
      'cơm hẻm 1234 45k': 45000,
      'học phí năm 2026': null,
      'học phí năm 2026 5tr': 5000000,
      'giảm 1500% còn 200k': 200000,
      'sữa 1500 ml 60k': 60000,
      'hai trăm gram thịt 50k': 50000,
      '2 trăm gram thịt 50k': 50000,
      'đổ xăng 5 lít': null,
      'xăng 5 lít 120k': 120000,
      '3 củ khoai 30k': 30000,
      'hai củ khoai': null,
      'một chục trứng 35k': 35000,
      'băng keo 3M 45k': 45000,
      'vải 3m': null,
      'sinh nhật ba mươi tuổi': null,
      'thưởng 19000000': 19000000,
      'thuê phòng 500000': 500000,
      'cho má 500000': 500000,
      'vé số 5000': 5000,
      'áo đỏ 200k': 200000,
      '45k đồ ăn': 45000,
    };

    for (final MapEntry<String, int?> entry in cases.entries) {
      test(entry.key, () => expect(one(entry.key).amount, entry.value));
    }
  });

  group('days and hours', () {
    const Map<String, String> cases = <String, String>{
      // Duckling, Time.
      'bữa nay': '2026-12-23 22:30',
      'ngày hôm qua': '2026-12-22 22:30',
      'ngày hôm kia': '2026-12-21 22:30',
      'chúa nhật': '2026-12-20 22:30',
      'mồng 3 tháng ba': '2026-03-03 22:30',
      'ngày mồng 3 tháng 3 năm 2017': '2017-03-03 22:30',
      'ngày 12 tháng 10 năm 2017': '2017-10-12 22:30',
      '3/3/17': '2017-03-03 22:30',
      'thứ ba vừa rồi': '2026-12-22 22:30',
      'thứ tư vừa rồi': '2026-12-16 22:30',
      'thứ 2 tuần này': '2026-12-21 22:30',
      'lúc 2 giờ sáng': '2026-12-23 02:00',
      '1:18 sáng': '2026-12-23 01:18',
      'vào lúc 3 giờ chiều': '2026-12-23 15:00',
      '3 giờ rưỡi chiều': '2026-12-23 15:30',
      'ba giờ rưỡi chiều': '2026-12-23 15:30',
      '3:30 chiều': '2026-12-23 15:30',
      '11 giờ kém 15': '2026-12-23 10:45',
      '10 giờ 45 phút': '2026-12-23 10:45',
      '10h45': '2026-12-23 10:45',
      '10g45': '2026-12-23 10:45',
      '8 giờ tối nay': '2026-12-23 20:00',
      '7:30 chiều ngày 20/4/2026': '2026-04-20 19:30',
      'tối qua': '2026-12-22 19:00',
      'tối hôm qua': '2026-12-22 19:00',
      'sáng chủ nhật': '2026-12-20 09:00',
      // chrono, vi.
      't2': '2026-12-21 22:30',
      'cn': '2026-12-20 22:30',
      '3 ngày trước': '2026-12-20 22:30',
      'hai ngày trước': '2026-12-21 22:30',
      '1 tuần trước': '2026-12-16 22:30',
      '2 tháng trước': '2026-10-23 22:30',
      '2 tiếng trước': '2026-12-23 20:30',
      '30 phút trước': '2026-12-23 22:00',
      'cách đây 3 ngày': '2026-12-20 22:30',
      'nửa tiếng trước': '2026-12-23 22:00',
      '7 giờ sáng': '2026-12-23 07:00',
      '12 giờ sáng': '2026-12-23 00:00',
      '1 giờ trưa': '2026-12-23 13:00',
      '11 giờ trưa': '2026-12-23 11:00',
      'sáng nay': '2026-12-23 09:00',
      // As people write them here.
      'lúc 8h tối': '2026-12-23 20:00',
      'tối qua lúc 8h': '2026-12-22 20:00',
      '8h tối qua': '2026-12-22 20:00',
      '20.12.2026': '2026-12-20 22:30',
    };

    for (final MapEntry<String, String> entry in cases.entries) {
      test(entry.key, () {
        final SpendingEntry said = one('phở ${entry.key} 45k');

        expect(said.at.toIso8601String().substring(0, 16).replaceFirst('T', ' '), entry.value);
        expect(said.amount, 45000);
        expect(said.title, 'Phở');
      });
    }
  });

  group('not a day or an hour', () {
    const Map<String, (String, int?)> cases = <String, (String, int?)>{
      'gửi xe 2 giờ 20k': ('Gửi xe 2 giờ', 20000),
      'thuê sân 2 giờ 300 nghìn': ('Thuê sân 2 giờ', 300000),
      'tôi qua nhà bạn 50k': ('Tôi qua nhà bạn', 50000),
      'lúc 8h tôi ăn phở 45k': ('Tôi ăn phở', 45000),
      'tiền nhà 3 tháng 2 triệu': ('Tiền nhà 3 tháng', 2000000),
      'tiền nhà 3 tháng hai triệu': ('Tiền nhà 3 tháng', 2000000),
      'đi ga t3 100k': ('Đi ga t3', 100000),
      'lì xì mùng 1 tết 200k': ('Lì xì mùng 1 tết', 200000),
      'ăn tối thứ 6 200k': ('Ăn tối', 200000),
    };

    for (final MapEntry<String, (String, int?)> entry in cases.entries) {
      test(entry.key, () => expect((one(entry.key).title, one(entry.key).amount), entry.value));
    }

    test('a meal says which eight o\'clock', () => expect(one('ăn tối lúc 8h 200k').at, DateTime(2026, 12, 23, 20)));
  });

  test('a sentence with no accents is read the same', () {
    expect(one('pho hai muoi lam nghin luc 8h toi').at, DateTime(2026, 12, 23, 20));
    expect(one('pho hai muoi lam nghin luc 8h toi').amount, 25000);
    expect(one('an pho 3 ngay truoc 45k').at.day, 20);
  });

  test('amounts in words are split like figures', () {
    expect(
      <(String, int?)>[for (final SpendingEntry e in SpendingText.entries('phở năm mươi nghìn, trà đá năm nghìn và gửi xe mười nghìn', now)) (e.title, e.amount)],
      <(String, int?)>[('Phở', 50000), ('Trà đá', 5000), ('Gửi xe', 10000)],
    );
  });
}
