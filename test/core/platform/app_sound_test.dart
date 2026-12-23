import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/platform/app_sound.dart';
import 'package:penny/core/widgets/app_presenters.dart';

void main() {
  const MethodChannel channel = MethodChannel('penny/sound');
  final TestDefaultBinaryMessenger messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('every kind of notice has its own sound, and the file is there', () {
    final Set<AppSound> sounds = AppNoticeKind.values.map((AppNoticeKind kind) => AppNotice(message: '', kind: kind).sound).toSet();

    expect(sounds, hasLength(AppNoticeKind.values.length));
    for (final AppSound sound in sounds) {
      expect(File(sound.asset).existsSync(), isTrue, reason: sound.asset);
    }
  });

  test('the phone is asked for the asset', () async {
    final List<MethodCall> calls = <MethodCall>[];

    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      calls.add(call);

      return null;
    });
    await AppSound.success.send();
    expect(calls.single.method, 'play');
    expect(calls.single.arguments, AppSound.success.asset);
  });

  test('a sound that cannot play is not a failure', () async {
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async => throw PlatformException(code: 'sound'));
    await expectLater(AppSound.error.send(), completes);
  });
}
