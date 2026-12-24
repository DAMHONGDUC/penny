import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:penny/core/router/app_routes.dart';
import 'package:penny/core/utils/date_formats.dart';
import 'package:penny/core/widgets/app_primitives.dart';
import 'package:penny/features/account/domain/account_gateway.dart';
import 'package:penny/features/account/providers.dart';
import 'package:penny/features/settings/providers.dart';
import 'package:penny/features/sync/providers.dart';
import 'package:penny/features/ai/providers.dart';
import 'package:penny/features/quick_note/domain/note_card.dart';
import 'package:penny/features/quick_note/domain/note_draft.dart';
import 'package:penny/features/quick_note/domain/note_entry.dart';
import 'package:penny/features/quick_note/domain/note_message.dart';
import 'package:penny/features/quick_note/presentation/note_edit_sheet.dart';
import 'package:penny/features/quick_note/presentation/quick_note_screen.dart';
import 'package:penny/features/quick_note/providers.dart';
import 'package:penny/features/transactions/providers.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/transactions/domain/entities/transaction_record.dart';

import '../helpers/fake_ai.dart';
import '../helpers/test_app.dart';

/// Signed out of the gateway's side; only the account deletion matters here.
final class _DeletingAccount implements AccountGateway {
  @override
  Stream<String?> watchUid() => Stream<String?>.value(null);

  @override
  Future<bool> deleteAccount() async => true;

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final Finder note = find.byType(QuickNoteScreen);
  Finder inNote(Finder finder) => find.descendant(of: note, matching: finder);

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
    await tester.enterText(inNote(find.byType(TextField)).last, text);
    await tester.tap(find.bySemanticsLabel('Gửi'));
    await loaded(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await TestApp.settle(tester);
  }

  Future<void> reopen(WidgetTester tester, TestApp app) async {
    await tap(tester, find.bySemanticsLabel('Quay lại'));
    expect(note, findsNothing);
    await app.open(tester, AppRoutes.quickNote);
  }

  Future<List<TransactionRecord>> saved(WidgetTester tester, TestApp app) async {
    return (await tester.runAsync(() => app.container(tester).read(transactionRepositoryProvider).listBetween(DateTime(2000), DateTime(2100))))!;
  }

  /// The rows themselves: reading a page back would wait on the category streams inside `runAsync`.
  Future<int> stored(WidgetTester tester, TestApp app) async {
    return (await tester.runAsync(() => app.db.select(app.db.quickNoteMessages).get()))!.length;
  }

  Future<void> seed(WidgetTester tester, TestApp app, List<NoteMessage> messages) async {
    await tester.runAsync(() async {
      for (final NoteMessage message in messages) {
        await app.container(tester).read(noteMessageRepositoryProvider).add(message);
      }
    });
  }

  NoteMessage message(int index, DateTime at, {List<NoteDraft>? cards}) => NoteMessage(id: 'm${'$index'.padLeft(3, '0')}', text: 'câu $index', sentAt: at, cards: cards);

  testWidgets('a saved card comes back saved, an unsaved one can still be edited and saved', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'cà phê 45k, grab 60k');
    await tap(tester, find.text('Lưu').first);
    await reopen(tester, app);

    expect(inNote(find.text('cà phê 45k, grab 60k')), findsOneWidget);
    expect(inNote(find.text('Hôm nay')), findsOneWidget);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);
    expect(find.byType(NoteEditSheet), findsNothing);

    await tap(tester, find.text('Sửa'));
    await tester.enterText(find.descendant(of: find.byType(NoteEditSheet), matching: find.byType(EditableText)).first, '70000');
    await tap(tester, find.text('Lưu').last);
    await reopen(tester, app);

    expect(find.text('Đã lưu'), findsNWidgets(2));
    expect(find.text('Lưu'), findsNothing);
    expect((await saved(tester, app)).map((TransactionRecord r) => r.amount), unorderedEquals(<int>[45000, 70000]));
    await app.close(tester);
  });

  testWidgets('loading the chat opens no sheet and asks Gemini nothing', (WidgetTester tester) async {
    final FakeAi ai = FakeAi();
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[aiBackendProvider.overrideWithValue(ai)]);
    final NoteEntry entry = NoteEntry(title: 'Phở', kind: CategoryKind.expense, at: DateTime.now(), amount: 40000);

    await seed(tester, app, <NoteMessage>[
      message(1, DateTime.now(), cards: <NoteDraft>[NoteDraft(NoteCard(entry: entry), 40000)]),
    ]);
    await app.open(tester, AppRoutes.quickNote);

    expect(inNote(find.text('câu 1')), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);
    expect(find.byType(NoteEditSheet), findsNothing);
    expect(ai.calls, 0);
    expect(await saved(tester, app), isEmpty);
    await app.close(tester);
  });

  testWidgets('one chat under day headings, newest at the bottom, older ones loaded on the way up', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    final DateTime now = DateTime.now();
    final DateTime old = DateTime(2026, 1, 5, 9);

    await seed(tester, app, <NoteMessage>[
      for (int i = 0; i < 30; i++) message(i, old.add(Duration(minutes: i))),
      for (int i = 30; i < 45; i++) message(i, DateTime(now.year, now.month, now.day, 0, 0, i)),
    ]);
    await app.open(tester, AppRoutes.quickNote);

    expect(inNote(find.text('câu 44')), findsOneWidget);
    expect(inNote(find.text('câu 0')), findsNothing);
    final Finder list = inNote(find.byType(Scrollable)).first;

    for (int i = 0; i < 60 && inNote(find.text('câu 0')).evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, 500));
      await TestApp.settle(tester);
    }
    expect(inNote(find.text('câu 0')), findsOneWidget);
    expect(inNote(find.text(AppDateFormats.day.format(old))), findsOneWidget);
    expect(tester.getTopLeft(inNote(find.text('câu 0'))).dy, lessThan(tester.getTopLeft(inNote(find.text('câu 1'))).dy));
    await app.close(tester);
  });

  testWidgets('clearing asks first, removes the messages and keeps the transactions', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);
    await app.open(tester, AppRoutes.quickNote);
    expect(find.bySemanticsLabel('Xoá lịch sử'), findsNothing);
    await write(tester, 'cà phê 45k');
    await tap(tester, find.text('Lưu').last);

    await tap(tester, find.bySemanticsLabel('Xoá lịch sử'));
    await tap(tester, find.text('Huỷ'));
    expect(await stored(tester, app), 1);

    await tap(tester, find.bySemanticsLabel('Xoá lịch sử'));
    await tap(tester, find.text('Xoá'));
    expect(inNote(find.text('cà phê 45k')), findsNothing);
    expect(await stored(tester, app), 0);
    expect(await saved(tester, app), hasLength(1));
    await reopen(tester, app);
    expect(inNote(find.text('cà phê 45k')), findsNothing);
    await app.close(tester);
  });

  testWidgets('deleting all data removes the chat', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester);

    await seed(tester, app, <NoteMessage>[message(1, DateTime.now())]);
    await tester.runAsync(() => app.container(tester).read(dataActionsProvider).deleteAll());
    expect(await stored(tester, app), 0);
    await app.close(tester);
  });

  testWidgets('deleting the account removes the chat and keeps the transactions', (WidgetTester tester) async {
    final TestApp app = await TestApp.pump(tester, overrides: <Override>[accountGatewayProvider.overrideWithValue(_DeletingAccount())]);
    await app.open(tester, AppRoutes.quickNote);
    await write(tester, 'cà phê 45k');
    await tap(tester, find.text('Lưu').last);
    await tap(tester, find.bySemanticsLabel('Quay lại'));

    expect(await tester.runAsync(() => app.container(tester).read(syncProvider.notifier).deleteAccount()), isTrue);
    expect(await stored(tester, app), 0);
    expect(await saved(tester, app), hasLength(1));
    await app.close(tester);
  });
}
