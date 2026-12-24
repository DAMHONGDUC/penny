import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/quick_note/data/repositories/local_note_message_repository.dart';
import 'package:penny/features/quick_note/domain/note_card.dart';
import 'package:penny/features/quick_note/domain/note_draft.dart';
import 'package:penny/features/quick_note/domain/note_entry.dart';
import 'package:penny/features/quick_note/domain/note_message.dart';
import 'package:penny/features/quick_note/domain/note_message_repository.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';

void main() {
  late AppDatabase db;
  late LocalNoteMessageRepository repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = LocalNoteMessageRepository(db, (String month, CategoryKind kind) async => const <Category>[], LocalTransactionRepository(db));
  });
  tearDown(() => db.close());

  NoteDraft draft(String title, int amount) {
    final NoteEntry entry = NoteEntry(title: title, kind: CategoryKind.expense, at: DateTime(2026, 12, 9, 12), amount: amount);

    return NoteDraft(NoteCard(entry: entry, byGemini: true), amount);
  }

  NoteMessage message(String id, int minute, {List<NoteDraft>? cards}) => NoteMessage(id: id, text: 'sentence $id', sentAt: DateTime(2026, 12, 9, 12, minute), cards: cards);

  test('a message comes back with its cards as corrected', () async {
    final NoteDraft card = draft('pho', 40000);
    final NoteMessage sent = message('m1', 1, cards: <NoteDraft>[card]);

    await repository.add(sent);
    card
      ..title = 'pho bo'
      ..amount = 45000
      ..walletId = 'cash'
      ..categoryPicked = true;
    await repository.update(sent);

    final NoteMessage read = (await repository.page()).single;
    final NoteDraft back = read.cards!.single;

    expect((read.id, read.text, read.sentAt), ('m1', 'sentence m1', sent.sentAt));
    expect((back.title, back.amount, back.walletId, back.categoryPicked, back.saved), ('pho bo', 45000, 'cash', true, null));
    expect((back.card.entry.title, back.card.entry.amount, back.card.byGemini), ('pho', 40000, true));
  });

  test('pages run from the newest back, each oldest first', () async {
    for (int i = 1; i <= 5; i++) {
      await repository.add(message('m$i', i, cards: <NoteDraft>[]));
    }

    final List<NoteMessage> newest = await repository.page(limit: 2);
    final List<NoteMessage> older = await repository.page(before: newest.first, limit: 2);
    final List<NoteMessage> oldest = await repository.page(before: older.first, limit: 2);

    expect(<String>[for (final NoteMessage m in newest) m.id], <String>['m4', 'm5']);
    expect(<String>[for (final NoteMessage m in older) m.id], <String>['m2', 'm3']);
    expect(<String>[for (final NoteMessage m in oldest) m.id], <String>['m1']);
  });

  test('clear removes every message, and a late change does not bring one back', () async {
    final NoteMessage sent = message('m1', 1, cards: <NoteDraft>[]);

    await repository.add(sent);
    await repository.clear();
    await repository.update(sent);

    expect(await repository.page(), isEmpty);
  });

  test('a failure never carries what was written', () async {
    await db.into(db.quickNoteMessages).insert(
          QuickNoteMessagesCompanion.insert(id: 'bad', message: 'secret words', sentAt: DateTime(2026, 12, 9), cards: 'secret words'),
        );

    await expectLater(
      repository.page(),
      throwsA(isA<NoteStoreException>().having((NoteStoreException e) => e.toString(), 'text', isNot(contains('secret')))),
    );
    await db.close();
    await expectLater(
      repository.add(NoteMessage(id: 'x', text: 'secret words', sentAt: DateTime(2026))),
      throwsA(isA<NoteStoreException>().having((NoteStoreException e) => e.toString(), 'text', isNot(contains('secret')))),
    );
  });
}
