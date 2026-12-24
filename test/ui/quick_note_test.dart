import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/constants/preference_keys.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/theme/app_style.dart';
import 'package:penny/core/widgets/app_controls.dart';
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:penny/features/ai/domain/ai_gateway.dart';
import 'package:penny/features/ai/providers.dart';
import 'package:penny/features/bill_scan/providers.dart';
import 'package:penny/core/utils/month_utils.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/categories/providers.dart';
import 'package:penny/features/qr/presentation/scan_screen.dart';
import 'package:penny/features/quick_note/presentation/note_edit_sheet.dart';
import 'package:penny/features/quick_note/presentation/note_review_card.dart';
import 'package:penny/features/quick_note/presentation/quick_note_screen.dart';
import 'package:penny/features/transactions/domain/entities/add_prefill.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';
import 'package:penny/features/transactions/presentation/add_transaction_screen.dart';
import 'package:penny/features/transactions/presentation/widgets/category_picker_card.dart';
import 'package:penny/features/transactions/presentation/widgets/wallet_picker.dart';
import 'package:penny/features/transactions/providers.dart';

import '../helpers/fake_ai.dart';
import '../helpers/test_app.dart';

void main() {
  const Map<String, Object> mockCamera = <String, Object>{PreferenceKeys.mockScan: true};
  final Finder note = find.byType(QuickNoteScreen);

  Future<List<TransactionRecord>> saved(WidgetTester tester, TestApp app) async =>
      (await tester.runAsync(() => app.container(tester).read(transactionRepositoryProvider).listBetween(DateTime(2000), DateTime(2100))))!;

  /// The loading ring never settles, so time and the database move in turns until it is gone.
  Future<void> loaded(WidgetTester tester) async {
    for (int i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      if (i > 3 && find.byType(AppLoading).evaluate().isEmpty) break;
    }
    await TestApp.settle(tester);
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(find.descendant(of: note, matching: find.byType(TextField)).last, text);
    await tester.tap(find.bySemanticsLabel('Gửi'));
    await loaded(tester);
  }

  for (final AppStyle style in AppStyle.values) {
    testWidgets('the bar\'s centre opens the quick note and Home\'s top row the QR scan (${style.name})', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester, style: style, preferences: <String, Object>{PreferenceKeys.mockScan: true});

      expect(find.bySemanticsLabel('Quét QR'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Ghi nhanh'));
      await TestApp.settle(tester);
      expect(note, findsOneWidget);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tap(find.bySemanticsLabel('Quay lại'));
      await TestApp.settle(tester);
      await tester.tap(find.bySemanticsLabel('Quét QR'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ScanScreen), findsOneWidget);
      await TestApp.settle(tester);
      await app.close(tester);
    });
  }

  testWidgets('a sentence gives a card, and nothing is saved before Save', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'cà phê 45k');

    // One transaction: its sheet is open already.
    expect(find.byType(NoteEditSheet), findsOneWidget);
    expect(await saved(tester, app), isEmpty);
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    expect(find.byType(NoteEditSheet), findsNothing);
    expect(find.text('−45.000 đ'), findsOneWidget);
    expect(find.text('Đã lưu'), findsOneWidget);
    final TransactionRecord record = (await saved(tester, app)).single;

    expect((record.title, record.amount, record.categoryId), ('Cà phê', 45000, 'coffee'));
    await app.close(tester);
  });

  testWidgets('the sheet changes the title, category and source, and the changes outlive closing it', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final Finder sheet = find.byType(NoteEditSheet);
    Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'phở 45k');

    await tester.enterText(inSheet(find.byType(EditableText)).at(1), 'Phở Thìn');
    tester.widget<CategoryPickerCard>(inSheet(find.byType(CategoryPickerCard))).onSelected(
      (await tester.runAsync(() => app.container(tester).read(monthCategoriesProvider((MonthUtils.currentKey(), CategoryKind.expense)).future)))!.firstWhere((Category c) => c.id == 'coffee'),
    );
    final WalletPicker wallets = tester.widget<WalletPicker>(inSheet(find.byType(WalletPicker)));
    final String other = wallets.wallets.firstWhere((Wallet w) => w.id != wallets.selectedId).id;

    wallets.onChanged(other);
    await TestApp.settle(tester);
    await tester.tap(find.byTooltip('Đóng').last);
    await TestApp.settle(tester);
    expect(sheet, findsNothing);
    expect(find.text('Phở Thìn'), findsOneWidget);
    expect(await saved(tester, app), isEmpty);
    await tester.tap(find.text('Sửa'));
    await TestApp.settle(tester);
    await tester.enterText(inSheet(find.byType(EditableText)).first, '');
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    expect(sheet, findsOneWidget);
    await tester.enterText(inSheet(find.byType(EditableText)).first, '50000');
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    final TransactionRecord record = (await saved(tester, app)).single;

    expect((record.title, record.amount, record.categoryId, record.walletId), ('Phở Thìn', 50000, 'coffee', other));
    await app.close(tester);
  });

  testWidgets('a sentence with no amount is answered in words, with nothing to tap', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'cà phê');

    expect(find.textContaining('Chưa rõ.'), findsOneWidget);
    expect(find.byType(NoteReviewCard), findsNothing);
    expect(find.text('Lưu'), findsNothing);
    await app.close(tester);
  });

  testWidgets('several give cards with no sheet; More details opens the add screen, and saving there comes back to the chat', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'cà phê 45k, grab 60k');
    expect(find.byType(NoteEditSheet), findsNothing);
    await tester.tap(find.text('Sửa').first);
    await TestApp.settle(tester);
    await tester.tap(find.text('Thêm chi tiết'));
    await TestApp.settle(tester);

    expect(find.byType(AddTransactionScreen), findsOneWidget);
    expect(find.text('45.000'), findsOneWidget);
    await tester.tap(find.text('Lưu').last);
    await TestApp.settle(tester);
    expect(find.byType(AddTransactionScreen), findsNothing);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('only a hard sentence goes to Gemini, without a question first; off sends nothing', (WidgetTester tester) async {
    for (final bool on in <bool>[true, false]) {
      final FakeAi ai = FakeAi();
      final TestApp app = await TestApp.pump(
        tester,
        preferences: <String, Object>{if (!on) PreferenceKeys.aiEnabled: false},
        overrides: <Override>[aiBackendProvider.overrideWithValue(ai)],
      );
      await app.open(tester, AppRoutes.quickNote);
      await write(tester, 'cà phê 45k');
      await tester.tap(find.byTooltip('Đóng').last);
      await TestApp.settle(tester);
      await write(tester, 'aaaa');
      expect(ai.calls, 0);
      await write(tester, 'coffee fifty thousand');
      expect(ai.sentences, on ? <String>['coffee fifty thousand'] : isEmpty);
      expect(find.textContaining('Chưa rõ.'), findsNWidgets(2));
      await app.close(tester);
    }
  });

  testWidgets('a card Gemini read is marked, and not saved by itself', (WidgetTester tester) async {
    final FakeAi ai = FakeAi()..notes = <AiNote>[const AiNote(title: 'cà phê', kind: CategoryKind.expense, amount: 50000)];
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[aiBackendProvider.overrideWithValue(ai)]);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'coffee fifty thousand');

    expect(ai.sentences, <String>['coffee fifty thousand']);
    expect(find.text('−50.000 đ'), findsOneWidget);
    expect(find.descendant(of: find.byType(NoteReviewCard), matching: find.text('Penny AI')), findsOneWidget);
    expect(await saved(tester, app), isEmpty);
    await app.close(tester);
  });

  testWidgets('the chat shows the AI tag only while it may be asked', (WidgetTester tester) async {
    for (final (AiGateway? ai, bool? on, Matcher shown) in <(AiGateway?, bool?, Matcher)>[
      (FakeAi(), true, findsOneWidget),
      (FakeAi(), false, findsNothing),
      (FakeAi(), null, findsOneWidget),
      (null, true, findsNothing),
    ]) {
      final TestApp app = await TestApp.pump(
        tester,
        preferences: <String, Object>{PreferenceKeys.aiEnabled: ?on},
        overrides: <Override>[aiBackendProvider.overrideWithValue(ai)],
      );
      await app.open(tester, AppRoutes.quickNote);
      expect(find.text('Penny AI'), shown);
      await app.close(tester);
    }
  });

  testWidgets('Settings shows the switch only where Gemini can be used, and off means off', (WidgetTester tester) async {
    final FakeAi ai = FakeAi();
    final TestApp app = await TestApp.pump(tester, preferences: mockCamera, overrides: <Override>[aiBackendProvider.overrideWithValue(ai)]);
    await app.open(tester, AppRoutes.settings);
    final Finder toggle = find.byWidgetPredicate((Widget w) => w is AppSwitch && w.semanticLabel == 'Nhờ Gemini đọc giúp');

    await TestApp.scrollTo(tester, toggle);
    expect(app.container(tester).read(aiGatewayProvider), same(ai));
    await tester.tap(toggle);
    await TestApp.settle(tester);
    expect(app.container(tester).read(aiGatewayProvider), isNull);
    await app.close(tester);
  });

  group('add screen', () {
    testWidgets('Gemini is asked once typing rests for a second, and never replaces the user\'s pick', (WidgetTester tester) async {
      final FakeAi ai = FakeAi()..category = 'Du lịch';
      final TestApp app = await TestApp.pump(tester, preferences: mockCamera, overrides: <Override>[aiBackendProvider.overrideWithValue(ai)]);
      await app.open(tester, AppRoutes.add);
      final Finder title = find.byType(TextField).at(1);

      await tester.enterText(title, 'Xyz');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.enterText(title, 'Xyz abc');
      await tester.pump(const Duration(milliseconds: 900));
      expect(ai.titles, isEmpty);
      await tester.pump(const Duration(milliseconds: 200));
      await TestApp.settle(tester);
      expect(ai.titles, <String>['Xyz abc']);
      expect(find.text('Gợi ý'), findsOneWidget);
      await tester.enterText(title, 'cà phê');
      await TestApp.settle(tester);
      await tester.enterText(title, 'Xyz abc');
      await tester.pump(const Duration(seconds: 2));
      await TestApp.settle(tester);
      expect(ai.titles, <String>['Xyz abc']);
      await app.close(tester);
    });

    testWidgets('a bill fills the form, tags what it filled, and keeps no photo', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester);
      await app.open(tester, AppRoutes.add, extra: AddPrefill(amount: 90000, title: 'Phở Thìn', note: 'Phở bò', at: DateTime.now()));

      expect(find.text('90.000'), findsOneWidget);
      expect(find.text('Phở Thìn'), findsOneWidget);
      // Amount, title and note, category, and date.
      expect(find.text('Gợi ý', skipOffstage: false), findsNWidgets(4));
      await tester.enterText(find.byType(TextField).first, '95000');
      await tester.pump();
      expect(find.text('Gợi ý', skipOffstage: false), findsNWidgets(3));
      await tester.tap(find.text('Lưu'));
      await TestApp.settle(tester);
      final TransactionRecord record = (await saved(tester, app)).single;

      expect((record.amount, record.note, record.hasBill), (95000, 'Phở bò', false));
      await app.close(tester);
    });

    testWidgets('a bill with no amount puts the cursor there', (WidgetTester tester) async {
      final TestApp app = await TestApp.pump(tester);
      await app.open(tester, AppRoutes.add, extra: const AddPrefill(title: 'Phở Thìn'));

      expect(tester.widget<EditableText>(find.byType(EditableText).first).focusNode.hasFocus, isTrue);
      await app.close(tester);
    });
  });

  testWidgets('Bill mode: a picked photo is read into the add form and its copy deleted', (WidgetTester tester) async {
    final Uint8List jpeg = img.encodeJpg(img.Image(width: 40, height: 60));
    final FakeAi ai = FakeAi()..bill = const AiBill(shop: 'WinMart', total: 120000);
    final TestApp app = await TestApp.pump(
      tester,
      preferences: mockCamera,
      overrides: <Override>[aiBackendProvider.overrideWithValue(ai), billScanProvider.overrideWithValue(true)],
    );
    await app.open(tester, AppRoutes.quickNote);
    await tester.tap(find.bySemanticsLabel('Chụp hoá đơn'));
    await TestApp.settle(tester);
    expect(tester.widget<AppSegmented<ScanMode>>(find.byType(AppSegmented<ScanMode>)).selected, ScanMode.receipt);

    final File picked = File('${Directory.systemTemp.createTempSync('picked').path}/bill.jpg')..writeAsBytesSync(jpeg);
    const MethodChannel picker = MethodChannel('plugins.flutter.io/image_picker');

    addTearDown(() => picked.parent.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(picker, (MethodCall _) async => picked.path);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(picker, null));
    await tester.tap(find.text('Từ ảnh'));
    await tester.pump();
    for (int i = 0; i < 100 && find.byType(AddTransactionScreen).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await TestApp.settle(tester);

    expect(ai.photos, hasLength(1));
    expect(find.text('120.000'), findsOneWidget);
    expect(find.text('WinMart'), findsOneWidget);
    expect(picked.existsSync(), isFalse);
    await app.close(tester);
  });
}
