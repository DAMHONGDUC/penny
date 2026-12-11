import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/platform/photo_library.dart';
import 'package:penny/features/bills/data/bill_album.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late List<Uint8List> saved;
  late PhotoSaveResult answer;
  late BillAlbum album;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    saved = <Uint8List>[];
    answer = PhotoSaveResult.album;
    album = BillAlbum(preferences, save: (Uint8List bytes, DateTime _) async {
      saved.add(bytes);

      return answer;
    });
  });

  final Uint8List bill = Uint8List.fromList(<int>[1, 2, 3]);
  final DateTime at = DateTime(2026, 12, 9);

  test('the same picture is added to the album once', () async {
    expect(await album.addOnce(bill, at), PhotoSaveResult.album);
    expect(await album.addOnce(Uint8List.fromList(<int>[1, 2, 3]), at), isNull);
    expect(saved, hasLength(1));
  });

  test('another picture is added', () async {
    await album.addOnce(bill, at);
    await album.addOnce(Uint8List.fromList(<int>[4, 5, 6]), at);

    expect(saved, hasLength(2));
  });

  test('a refused save is not remembered, so the next try asks again', () async {
    answer = PhotoSaveResult.denied;
    await album.addOnce(bill, at);
    answer = PhotoSaveResult.recents;

    expect(await album.addOnce(bill, at), PhotoSaveResult.recents);
    expect(preferences.getStringList(PreferenceKeys.billAlbumHashes), hasLength(1));
  });

  test('the hash is the sha256 of the bytes', () async {
    expect(await BillAlbum.sha256Of(Uint8List(0)), 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
  });
}
