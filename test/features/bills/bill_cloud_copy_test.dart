import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:penny/features/bills/data/bill_cloud.dart';
import 'package:penny/features/bills/data/bill_photo_store.dart';
import 'package:penny/features/bills/data/bill_upload_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds uploads in memory by relative path.
final class _FakeCloud implements BillCloud {
  _FakeCloud([this.owner = 'u1']);

  @override
  final String owner;

  final Map<String, Uint8List> files = <String, Uint8List>{};
  bool failUploads = false;

  @override
  Future<void> upload(String relativePath, File file) async {
    if (failUploads) throw StateError('offline');
    files[relativePath] = await file.readAsBytes();
  }

  @override
  Future<bool> download(String relativePath, File target) async {
    final Uint8List? bytes = files[relativePath];

    if (bytes == null) return false;
    await target.parent.create(recursive: true);
    await target.writeAsBytes(bytes);

    return true;
  }

  @override
  Future<void> delete(String relativePath) async => files.remove(relativePath);
}

void main() {
  late Directory phoneA;
  late Directory phoneB;
  late _FakeCloud cloud;

  setUp(() async {
    phoneA = await Directory.systemTemp.createTemp('penny_a');
    phoneB = await Directory.systemTemp.createTemp('penny_b');
    cloud = _FakeCloud();
  });

  tearDown(() async {
    await phoneA.delete(recursive: true);
    await phoneB.delete(recursive: true);
  });

  Uint8List photo() => img.encodePng(img.Image(width: 40, height: 30));

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

  test('the storage path keeps only the file name under the user', () {
    expect(FirebaseBillCloud.pathOf('u1', 'bills/t1_5.jpg'), 'users/u1/bills/t1_5.jpg');
  });

  test('a saved photo is copied up, and another phone fetches it when it shows it', () async {
    final BillPhotoStore storeA = BillPhotoStore(root: () async => phoneA, cloud: cloud);
    final BillPhotoStore storeB = BillPhotoStore(root: () async => phoneB, cloud: cloud);
    final BillPhotoPaths paths = await storeA.save('t1', photo());

    await settle();
    expect(cloud.files.keys, containsAll(<String>[paths.photoPath, paths.thumbPath]));
    final File fetched = await storeB.fetch(paths.thumbPath);

    expect(await fetched.exists(), isTrue);
  });

  test('deleting removes the device file and the cloud copy', () async {
    final BillPhotoStore store = BillPhotoStore(root: () async => phoneA, cloud: cloud);
    final BillPhotoPaths paths = await store.save('t1', photo());

    await settle();
    await store.delete(<String?>[paths.photoPath, paths.thumbPath]);
    await settle();
    expect(cloud.files, isEmpty);
    expect(await File('${phoneA.path}/${paths.photoPath}').exists(), isFalse);
  });

  test('phone-only mode never touches a cloud, and a missing file stays missing', () async {
    final BillPhotoStore store = BillPhotoStore(root: () async => phoneA);
    final File file = await store.fetch('bills/none.jpg');

    expect(await file.exists(), isFalse);
    expect(await store.upload(<String?>['bills/none.jpg'], to: null), 0);
  });

  test('moving: upload counts what landed, a failure skips only that file, download fills the gaps', () async {
    final BillPhotoStore local = BillPhotoStore(root: () async => phoneA);
    final BillPhotoPaths paths = await local.save('t1', photo());
    final List<String?> all = <String?>[paths.photoPath, paths.thumbPath, null, 'bills/gone.jpg'];

    cloud.failUploads = true;
    expect(await local.upload(all, to: cloud), 0);
    cloud.failUploads = false;
    expect(await local.upload(all, to: cloud), 2);
    final BillPhotoStore other = BillPhotoStore(root: () async => phoneB);

    expect(await other.downloadMissing(all, from: cloud), 2);
    expect(await other.downloadMissing(all, from: cloud), 0);
  });

  group('upload queue', () {
    late BillUploadQueue queue;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      queue = BillUploadQueue(await SharedPreferences.getInstance());
    });

    test('a photo saved offline waits, and the next retry sends it and empties the queue', () async {
      final BillPhotoStore store = BillPhotoStore(root: () async => phoneA, cloud: cloud, queue: queue);

      cloud.failUploads = true;
      final BillPhotoPaths paths = await store.save('t1', photo());

      await settle();
      expect(queue.pending('u1'), <String>[paths.photoPath, paths.thumbPath]);
      expect(await store.retryPending(), 0);
      cloud.failUploads = false;
      expect(await store.retryPending(), 2);
      expect(queue.pending('u1'), isEmpty);
      expect(cloud.files.keys, containsAll(<String>[paths.photoPath, paths.thumbPath]));
    });

    test('another account on this phone never sends the first account\'s photos', () async {
      final BillPhotoStore first = BillPhotoStore(root: () async => phoneA, cloud: cloud, queue: queue);
      final _FakeCloud otherCloud = _FakeCloud('u2');
      final BillPhotoStore second = BillPhotoStore(root: () async => phoneA, cloud: otherCloud, queue: queue);

      cloud.failUploads = true;
      await first.save('t1', photo());
      await settle();
      expect(await second.retryPending(), 0);
      expect(otherCloud.files, isEmpty);
      expect(queue.pending('u1'), hasLength(2));
    });

    test('deleting a waiting photo, or losing its file, drops it from the queue', () async {
      final BillPhotoStore store = BillPhotoStore(root: () async => phoneA, cloud: cloud, queue: queue);

      cloud.failUploads = true;
      final BillPhotoPaths paths = await store.save('t1', photo());

      await settle();
      await store.delete(<String?>[paths.photoPath]);
      expect(queue.pending('u1'), <String>[paths.thumbPath]);
      await File('${phoneA.path}/${paths.thumbPath}').delete();
      cloud.failUploads = false;
      expect(await store.retryPending(), 0);
      expect(queue.pending('u1'), isEmpty);
    });

    test('phone-only mode has nothing to retry', () async {
      expect(await BillPhotoStore(root: () async => phoneA, queue: queue).retryPending(), 0);
    });
  });
}
