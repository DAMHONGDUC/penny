import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/platform/voice_input.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_palette.dart';
import 'package:penny/core/theme/app_spacing.dart';
import 'package:penny/core/widgets/app_button.dart';
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:penny/core/widgets/app_status_pill.dart';
import 'package:penny/features/ai/domain/ai_gateway.dart';
import 'package:penny/features/ai/providers.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/quick_note/presentation/note_review_card.dart';
import 'package:penny/features/quick_note/presentation/quick_note_screen.dart';

import '../helpers/fake_ai.dart';
import '../helpers/fake_voice.dart';
import '../helpers/test_app.dart';

void main() {
  final Finder screen = find.byType(QuickNoteScreen);
  final Finder card = find.byType(NoteReviewCard);
  final Finder box = find.descendant(of: screen, matching: find.byType(TextField)).last;
  final Finder frame = find.descendant(of: screen, matching: find.byType(AnimatedContainer)).last;

  Color border(WidgetTester tester) {
    final DecoratedBox painted = tester.widget<DecoratedBox>(find.descendant(of: frame, matching: find.byType(DecoratedBox)).first);

    return ((painted.decoration as BoxDecoration).border! as Border).top.color;
  }

  Future<TestApp> open(WidgetTester tester, {FakeVoice? voice, FakeAi? ai}) async {
    final TestApp app = await TestApp.pump(
      tester,
      overrides: <Override>[voiceInputProvider.overrideWithValue(voice ?? FakeVoice()), if (ai != null) aiBackendProvider.overrideWithValue(ai)],
    );

    await app.open(tester, AppRoutes.quickNote);

    return app;
  }

  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  // In the app's fonts the card was 167 high at 390 wide and 161.5 at 360 before it was made smaller.
  for (final (double width, double before) in <(double, double)>[(390, 167), (360, 161.5)]) {
    testWidgets('a card is a quarter shorter and keeps everything, $width wide', (WidgetTester tester) async {
      await TestApp.loadFonts(tester);
      final FakeAi ai = FakeAi()..notes = <AiNote>[const AiNote(title: 'cà phê', kind: CategoryKind.expense, amount: 50000)];
      final TestApp app = await open(tester, ai: ai);

      tester.view.physicalSize = Size(width, 844) * 3;
      await tester.pump();
      await tester.enterText(box, 'coffee fifty thousand');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Gửi'));
      for (int i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        if (i > 3 && find.byType(AppLoading).evaluate().isEmpty) break;
      }
      await TestApp.settle(tester);
      // Its sheet opened by itself.
      await tester.tap(find.byTooltip('Đóng').last);
      await TestApp.settle(tester);
      Finder inCard(Finder finder) => find.descendant(of: card, matching: finder);

      expect(tester.getSize(card).height, lessThanOrEqualTo(before * 0.75));
      final Rect chat = tester.getRect(find.descendant(of: screen, matching: find.byType(ListView)));
      final Rect shown = tester.getRect(card);
      final double room = chat.width - AppSpacing.gutter * 2;

      expect(shown.width, moreOrLessEquals(room * NoteReviewCard.widthShare, epsilon: 0.5));
      expect(shown.left, moreOrLessEquals(chat.left + AppSpacing.gutter, epsilon: 0.5));
      // The user's own words stay on the other side.
      expect(tester.getRect(find.text('coffee fifty thousand')).right, greaterThan(shown.right));
      final Rect edit = tester.getRect(inCard(find.widgetWithText(AppButton, 'Sửa')));
      final Rect save = tester.getRect(inCard(find.widgetWithText(AppButton, 'Lưu')));

      expect(edit.width, moreOrLessEquals(save.width, epsilon: 0.5));
      expect(edit.left - shown.left, moreOrLessEquals(AppSpacing.w16, epsilon: 0.5));
      expect(shown.right - save.right, moreOrLessEquals(AppSpacing.w16, epsilon: 0.5));
      expect(save.left - edit.right, moreOrLessEquals(AppSpacing.actionGap, epsilon: 0.5));
      expect(inCard(find.text('Cà phê')), findsOneWidget);
      expect(inCard(find.text('−50.000 đ')), findsOneWidget);
      expect(inCard(find.textContaining('Hôm nay · ')), findsOneWidget);
      expect(inCard(find.textContaining('Tiền mặt')), findsOneWidget);
      expect(inCard(find.text('Penny AI')), findsOneWidget);
      // One line in the app's fonts: the day and the source do not wrap here.
      expect(tester.getSize(inCard(find.textContaining('Hôm nay · '))).height, lessThan(AppSpacing.h20));
      final RichText line = tester.widget<RichText>(inCard(find.descendant(of: find.textContaining('Hôm nay · '), matching: find.byType(RichText))));

      expect((line.maxLines, line.overflow), (null, TextOverflow.clip));
      for (final String label in <String>['Sửa', 'Lưu']) {
        expect(tester.getSize(inCard(find.widgetWithText(AppButton, label))).height, greaterThanOrEqualTo(AppSpacing.touchTarget));
      }
      await tester.tap(inCard(find.text('Lưu')));
      await TestApp.settle(tester);
      expect(tester.getSize(inCard(find.byType(TextButton))).height, greaterThanOrEqualTo(AppSpacing.touchTarget));
      expect(tester.getSize(card).height, lessThanOrEqualTo(before * 0.75));
      expect(tester.getSize(card).width, shown.width);
      expect(tester.getRect(inCard(find.byType(AppStatusPill))).left - shown.left, moreOrLessEquals(AppSpacing.w16, epsilon: 0.5));
      expect(shown.right - tester.getRect(inCard(find.byType(TextButton))).right, moreOrLessEquals(AppSpacing.w16, epsilon: 0.5));
      await app.close(tester);
    });
  }

  testWidgets('a card holds its actions on a narrow screen with large text', (WidgetTester tester) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final TestApp app = await open(tester);

    tester.view.physicalSize = const Size(360, 844) * 3;
    await tester.pump();
    await tester.enterText(box, 'cà phê 45k, grab 60k');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Gửi'));
    for (int i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      if (i > 3 && find.byType(AppLoading).evaluate().isEmpty) break;
    }
    await TestApp.settle(tester);
    // Enlarged only now: the welcome chips before the first sentence are not this test's subject.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await TestApp.settle(tester);
    // An overflow would fail the test by itself.
    expect(card, findsWidgets);
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    await TestApp.settle(tester);
    await tester.tap(find.descendant(of: card, matching: find.text('Lưu')).first);
    await TestApp.settle(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await TestApp.settle(tester);
    expect(find.byType(AppStatusPill), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the border shows when idle and blends to a soft accent on focus and the full one while listening', (WidgetTester tester) async {
    for (final Brightness brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final FakeVoice voice = FakeVoice();
      final TestApp app = await open(tester, voice: voice);
      final AppPalette palette = tester.element(screen).palette;

      expect(border(tester), palette.focusBorder);
      FocusManager.instance.primaryFocus?.unfocus();
      await TestApp.settle(tester);
      expect(border(tester), palette.dash);
      await tester.tap(box);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(border(tester), isNot(anyOf(palette.dash, palette.focusBorder)));
      await TestApp.settle(tester);
      expect(border(tester), palette.focusBorder);
      expect(palette.focusBorder, isNot(palette.primary));
      FocusManager.instance.primaryFocus?.unfocus();
      await TestApp.settle(tester);
      await tester.tap(find.bySemanticsLabel('Nói'));
      await TestApp.settle(tester);
      expect(border(tester), palette.primary);
      voice.end('');
      await TestApp.settle(tester);
      await app.close(tester);
    }
  });

  testWidgets('voice grows and shrinks the box in steps, keeping what was typed', (WidgetTester tester) async {
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice: voice);
    final double idle = tester.getSize(frame).height;

    // Speech is offered only on an empty box: the first words are said, then more.
    await tester.tap(find.bySemanticsLabel('Nói'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final double between = tester.getSize(frame).height;

    await TestApp.settle(tester);
    final double listening = tester.getSize(frame).height;

    expect(between, allOf(greaterThan(idle), lessThan(listening)));
    voice.say('phở 45k');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Dừng nghe'));
    voice.end('phở 45k');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getSize(frame).height, allOf(greaterThan(idle), lessThan(listening)));
    await TestApp.settle(tester);
    expect(tester.getSize(frame).height, idle);
    expect(tester.widget<TextField>(box).controller!.text, 'phở 45k');
    await app.close(tester);
  });

  testWidgets('with Reduce Motion the border and the box change at once', (WidgetTester tester) async {
    reduceMotion(tester);
    final FakeVoice voice = FakeVoice();
    final TestApp app = await open(tester, voice: voice);
    final AppPalette palette = tester.element(screen).palette;
    final double idle = tester.getSize(frame).height;

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.pump();
    expect(border(tester), palette.dash);
    await tester.tap(find.bySemanticsLabel('Nói'));
    await tester.pump();
    await tester.pump();
    final double listening = tester.getSize(frame).height;

    expect(border(tester), palette.primary);
    expect(listening, greaterThan(idle));
    await TestApp.settle(tester);
    expect(tester.getSize(frame).height, listening);
    expect(find.bySemanticsLabel('Nói'), findsNothing);
    voice.end('');
    await TestApp.settle(tester);
    await app.close(tester);
  });
}
