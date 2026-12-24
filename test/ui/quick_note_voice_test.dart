import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/permissions/permission_gateway.dart';
import 'package:penny/core/permissions/permission_guard.dart';
import 'package:penny/core/platform/voice_input.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/features/quick_note/presentation/quick_note_screen.dart';

import 'package:penny/features/quick_note/presentation/voice_wave.dart';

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

  testWidgets('the wave shows only while listening, moves with the voice and rests in silence', (WidgetTester tester) async {
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice);

    expect(find.byType(VoiceWave), findsNothing);
    await tester.tap(speak());
    await TestApp.settle(tester);
    expect(find.byType(VoiceWave), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    // The words on top, the voice under them.
    expect(tester.getBottomLeft(box).dy, lessThanOrEqualTo(tester.getTopLeft(find.byType(VoiceWave)).dy));
    voice.sound(0.8);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.binding.hasScheduledFrame, isTrue);
    voice.sound(0);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    voice.end('phở 45k');
    await TestApp.settle(tester);
    expect(find.byType(VoiceWave), findsNothing);
    // The box did not take the focus back, which would open the keyboard.
    expect(tester.testTextInput.isVisible, isFalse);
    // A late sound after the end is ignored.
    voice.sound(1);
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('with Reduce Motion the wave never runs by itself', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice);

    await tester.tap(speak());
    await TestApp.settle(tester);
    voice.sound(0.8);
    await tester.pump();
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
    voice.end('');
    await TestApp.settle(tester);
    await app.close(tester);
  });

  testWidgets('the X ends listening and puts back what was there before', (WidgetTester tester) async {
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice);
    final Finder discard = find.bySemanticsLabel('Huỷ, bỏ phần vừa nói');

    expect(discard, findsNothing);
    await tester.tap(speak());
    await TestApp.settle(tester);
    voice.say('phở 45k');
    await tester.pump();
    expect(text(tester), 'phở 45k');
    await tester.tap(discard);
    await TestApp.settle(tester);
    expect(voice.cancels, 1);
    expect(text(tester), '');
    expect(find.byType(VoiceWave), findsNothing);
    expect(find.text('Penny chưa nghe thấy gì'), findsNothing);
    expect(speak(), findsOneWidget);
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
    final List<double> levels = <double>[];

    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
      expect((call.method, call.arguments), ('listen', 'vi-VN'));
      await messenger.handlePlatformMessage(channel.name, channel.codec.encodeMethodCall(const MethodCall('partial', 'phở')), null);
      await messenger.handlePlatformMessage(channel.name, channel.codec.encodeMethodCall(const MethodCall('level', 0.5)), null);

      return 'phở 45k';
    });
    expect(await ChannelVoiceInput().listen(locale: 'vi-VN', onPartial: partials.add, onLevel: levels.add), 'phở 45k');
    expect(partials, <String>['phở']);
    expect(levels, <double>[0.5]);
  });
}
