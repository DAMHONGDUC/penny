import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/permissions/permission_guard.dart';
import 'package:penny/core/platform/voice_input.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/quick_note/presentation/quick_note_screen.dart';

import '../helpers/fake_voice.dart';
import '../helpers/test_app.dart';

void main() {
  Finder speak() => find.bySemanticsLabel('Nói');
  Finder stop() => find.bySemanticsLabel('Dừng nghe');
  Finder send() => find.bySemanticsLabel('Gửi');
  final Finder box = find.descendant(of: find.byType(QuickNoteScreen), matching: find.byType(TextField)).last;

  Future<TestApp> open(WidgetTester tester, FakeVoice voice) async {
    final TestApp app = await TestApp.pump(
      tester,
      overrides: <Override>[voiceInputProvider.overrideWithValue(voice)],
    );

    await app.open(tester, AppRoutes.quickNote);

    return app;
  }

  String text(WidgetTester tester) => tester.widget<TextField>(box).controller!.text;

  testWidgets('speech fills the box as it is heard, and only Send reads it', (WidgetTester tester) async {
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice);

    expect(send(), findsNothing);
    await tester.tap(speak());
    await TestApp.settle(tester);
    expect(stop(), findsOneWidget);
    voice.say('phở');
    await tester.pump();
    expect(text(tester), 'phở');
    await tester.tap(stop());
    expect(voice.stops, 1);
    voice.end('phở 45.000');
    await TestApp.settle(tester);
    expect(text(tester), 'phở 45.000');
    expect(find.text('−45.000 đ'), findsNothing);
    await tester.tap(send());
    await TestApp.settle(tester);
    expect(find.text('−45.000 đ'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('a tap into the box ends listening and keeps the words', (WidgetTester tester) async {
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice);

    await tester.tap(speak());
    await TestApp.settle(tester);
    voice.say('phở 45k');
    await tester.pump();
    await tester.tap(box);
    await TestApp.settle(tester);
    expect(voice.cancels, 1);
    expect(stop(), findsNothing);
    expect(text(tester), 'phở 45k');
    await app.close(tester);
  });

  testWidgets('silence and a failure each say so, and leaving stops the microphone', (WidgetTester tester) async {
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice);

    await tester.tap(speak());
    await tester.pump();
    await tester.pump();
    voice.end('');
    await tester.pump();
    await tester.pump();
    expect(find.text('Penny chưa nghe thấy gì'), findsOneWidget);
    await TestApp.settle(tester);
    await tester.pump(const Duration(seconds: 6));
    await TestApp.settle(tester);
    await tester.tap(speak());
    await tester.pump();
    await tester.pump();
    voice.fail();
    await tester.pump();
    await tester.pump();
    expect(find.text('Chưa nghe được. Thử lại hoặc gõ tay nhé.'), findsOneWidget);
    await TestApp.settle(tester);
    await tester.pump(const Duration(seconds: 6));
    await TestApp.settle(tester);
    await tester.tap(speak());
    await TestApp.settle(tester);
    await tester.tap(find.bySemanticsLabel('Quay lại'));
    await TestApp.settle(tester);
    expect(voice.cancels, 1);
    await app.close(tester);
  });

  testWidgets('a refused permission shows the way to Settings and does not listen', (WidgetTester tester) async {
    final TestApp app = await open(tester, FakeVoice());

    app.permissions.states[AppPermission.voice] = PermissionState.denied;
    await tester.tap(speak());
    await TestApp.settle(tester);
    expect(find.byType(PermissionGuideSheet), findsOneWidget);
    expect(stop(), findsNothing);
    await app.close(tester);
  });

  test('the channel passes the words on the way and the last ones', () async {
    const MethodChannel channel = MethodChannel('penny/voice');
    final TestDefaultBinaryMessenger messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    final List<String> partials = <String>[];

    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      expect((call.method, call.arguments), ('listen', 'vi-VN'));
      await messenger.handlePlatformMessage(channel.name, channel.codec.encodeMethodCall(const MethodCall('partial', 'phở')), null);

      return 'phở 45k';
    });
    expect(await ChannelVoiceInput().listen(locale: 'vi-VN', onPartial: partials.add), 'phở 45k');
    expect(partials, <String>['phở']);
  });
}
