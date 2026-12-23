import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:penny/core/utils/image_shrink.dart';
import 'package:penny/features/ai/domain/ai_gateway.dart';
import 'package:penny/features/bill_scan/data/bill_reader.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/data/category_advisor.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';
import 'package:penny/features/transactions/domain/entities/add_prefill.dart';

import '../../helpers/fake_ai.dart';
import '../../helpers/test_database.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 23, 14);
  const Category food = Category(id: 'food', name: 'Ăn uống', iconKey: 'food', kind: CategoryKind.expense, role: CategoryRole.spending, sortOrder: 0, inDailyBudget: true);
  late Directory temp;
  late Uint8List photo;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('bill_reader_test');
    final img.Image picture = img.Image(width: 1600, height: 3000);

    picture.exif.gpsIfd['GPSLatitudeRef'] = img.IfdValueAscii('N');
    photo = img.encodeJpg(picture);
  });
  tearDown(() => temp.delete(recursive: true));

  BillReader reader({FakeAi? ai, Future<List<String>> Function(String path)? readText}) {
    final db = TestDatabase.open();

    addTearDown(db.close);

    return BillReader(
      advisor: CategoryAdvisor(LocalTransactionRepository(db), () => ai),
      categories: (String _, CategoryKind _) async => <Category>[food],
      ai: () => ai,
      readText: readText ?? (String _) async => const <String>[],
      temporary: () async => temp,
    );
  }

  test('Gemini gets a small photo with no location, and fills the form', () async {
    final FakeAi ai = FakeAi()
      ..bill = AiBill(shop: 'Phở Thìn', total: 90000, category: 'Ăn uống', day: DateTime(2026, 12, 20), time: (hour: 12, minute: 5), items: <String>['Phở bò', 'Quẩy']);
    final AddPrefill bill = await reader(ai: ai).read(photo, now);

    expect((bill.amount, bill.title, bill.note, bill.at, bill.category?.id), (90000, 'Phở Thìn', 'Phở bò, Quẩy', DateTime(2026, 12, 20, 12, 5), 'food'));
    final img.Image sent = img.decodeJpg(ai.photos.single)!;

    expect(sent.height, BillReader.edge);
    expect(sent.exif.gpsIfd.isEmpty, isTrue);
    expect(temp.listSync(), isEmpty);
  });

  test('with Gemini failing, the phone reads it and its file is gone after', () async {
    String? read;
    final AddPrefill bill = await reader(
      ai: FakeAi()..error = Exception('429'),
      readText: (String path) async {
        read = path;
        expect(File(path).existsSync(), isTrue);

        return <String>['Quán A', 'Tổng cộng 55.000'];
      },
    ).read(photo, now);

    expect((bill.amount, bill.title), (55000, 'Quán A'));
    expect(File(read!).existsSync(), isFalse);
    expect(temp.listSync(), isEmpty);
  });

  test('a reader that fails leaves an empty form and no file', () async {
    final AddPrefill bill = await reader(readText: (String _) => throw Exception('no text')).read(photo, now);

    expect(bill.isEmpty, isTrue);
    expect(temp.listSync(), isEmpty);
  });

  test('a file left by an app closed in the middle is cleared', () async {
    final File left = File('${temp.path}/${BillReader.folder}/old.jpg')..createSync(recursive: true);

    await reader().read(photo, now);
    expect(left.existsSync(), isFalse);
  });

  test('a small photo is not enlarged', () async {
    final Uint8List small = await ImageShrink.toJpeg(img.encodeJpg(img.Image(width: 200, height: 100)), edge: BillReader.edge);

    expect(img.decodeJpg(small)!.width, 200);
  });
}
