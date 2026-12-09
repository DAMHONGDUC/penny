import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:penny/features/bills/data/bill_photo_store.dart';

void main() {
  late Directory root;
  late BillPhotoStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('penny_bills');
    store = BillPhotoStore(root: () async => root);
  });

  tearDown(() => root.delete(recursive: true));

  Uint8List photo(int width, int height) => img.encodePng(img.Image(width: width, height: height));

  test('a large photo is cut to 1600 and 320 on the long edge, keeping its shape', () async {
    final BillPhotoFiles files = await BillPhotoStore.compress(photo(4000, 3000));
    final img.Image full = img.decodeJpg(files.photo)!;
    final img.Image thumb = img.decodeJpg(files.thumb)!;

    expect((full.width, full.height), (1600, 1200));
    expect(thumb.width, 320);
  });

  test('a small photo is not enlarged', () async {
    final img.Image full = img.decodeJpg((await BillPhotoStore.compress(photo(800, 1000))).photo)!;

    expect((full.width, full.height), (800, 1000));
  });

  test('saved under bills with relative paths, and deleted again', () async {
    final BillPhotoPaths paths = await store.save('t1', photo(100, 100));

    expect(paths.photoPath.startsWith('bills/t1_'), isTrue);
    expect(await File('${root.path}/${paths.thumbPath}').exists(), isTrue);
    await store.delete(<String?>[paths.photoPath, paths.thumbPath, null]);
    expect(await File('${root.path}/${paths.photoPath}').exists(), isFalse);
  });

  test('bytes that are not an image are refused', () {
    expect(() => BillPhotoStore.compress(Uint8List.fromList(<int>[1, 2, 3])), throwsA(anything));
  });
}
