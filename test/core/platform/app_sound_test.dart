import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/platform/app_sound.dart';
import 'package:penny/core/widgets/app_presenters.dart';

void main() {
  const MethodChannel channel = MethodChannel('penny/sound');
  final TestDefaultBinaryMessenger messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('every set has its own sound for each kind of notice, and the file is there', () {
    final Set<AppSound> sounds = AppNoticeKind.values.map((AppNoticeKind kind) => AppNotice(message: '', kind: kind).sound).toSet();
    final Set<String> files = <String>{};

    expect(sounds, hasLength(AppNoticeKind.values.length));
    for (final NoticeSoundSet set in NoticeSoundSet.values.where((NoticeSoundSet set) => set != NoticeSoundSet.off)) {
      for (final AppSound sound in sounds) {
        final String asset = sound.assetIn(set)!;

        expect(File(asset).existsSync(), isTrue, reason: asset);
        files.add(File(asset).readAsBytesSync().join(','));
      }
    }
    expect(files, hasLength(9));
  });

  test('the phone is asked for the asset of the set', () async {
    final List<MethodCall> calls = <MethodCall>[];

    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      calls.add(call);

      return null;
    });
    await AppSound.success.send(NoticeSoundSet.drop);
    expect(calls.single.method, 'play');
    expect(calls.single.arguments, 'assets/sounds/drop_success.wav');
  });

  test('off plays nothing', () async {
    final List<MethodCall> calls = <MethodCall>[];

    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      calls.add(call);

      return null;
    });
    for (final AppSound sound in AppSound.values) {
      await sound.send(NoticeSoundSet.off);
    }
    expect(calls, isEmpty);
  });

  test('a sound that cannot play is not a failure', () async {
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async => throw PlatformException(code: 'sound'));
    await expectLater(AppSound.error.send(NoticeSoundSet.air), completes);
  });
}
