import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:penny/core/db/app_database.dart';
import 'package:penny/features/ai/domain/ai_ask.dart';
import 'package:penny/features/ai/domain/ai_gateway.dart';
import 'package:penny/features/categories/data/default_categories.dart';
import 'package:penny/features/categories/domain/entities/category.dart';
import 'package:penny/features/categories/domain/enums/category_enums.dart';
import 'package:penny/features/quick_note/data/quick_note_reader.dart';
import 'package:penny/features/quick_note/domain/note_card.dart';
import 'package:penny/features/transactions/data/category_advisor.dart';
import 'package:penny/features/transactions/data/repositories/local_transaction_repository.dart';

import '../../helpers/fake_ai.dart';
import '../../helpers/test_database.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 23, 14, 30);
  final List<Category> categories = <Category>[
    for (final DefaultCategory c in DefaultCategories.all)
      Category(id: c.id, name: c.name, iconKey: c.iconKey, kind: c.kind, role: c.role, sortOrder: 0, inDailyBudget: c.inDailyBudget),
  ];
  late AppDatabase db;
  late FakeAi ai;
  late QuickNoteReader reader;

  setUp(() {
    db = TestDatabase.open();
    ai = FakeAi();
    reader = QuickNoteReader(
      advisor: CategoryAdvisor(LocalTransactionRepository(db), () => ai),
      categories: (String _, CategoryKind kind) async => categories.where((Category c) => c.kind == kind).toList(),
      ai: () => ai,
    );
  });
  tearDown(() => db.close());

  Future<List<NoteCard>> read(String text) async => reader.refine(text, now, await reader.onPhone(text, now));

  test('an easy sentence never leaves the phone', () async {
    final NoteCard card = (await read('cà phê 45k')).single;

    expect((card.entry.amount, card.category?.id, card.byGemini), (45000, 'coffee', false));
    expect(ai.calls, 0);
  });

  test('only the category missing: only the title is asked about, once', () async {
    ai.category = categories.firstWhere((Category c) => c.id == 'gifts').name;
    final NoteCard card = (await read('xyz abc 45k')).single;

    expect((card.entry.amount, card.category?.id, card.byGemini), (45000, 'gifts', true));
    await read('xyz abc 60k');
    expect(ai.titles, <String>['Xyz abc']);
    expect(ai.sentences, isEmpty);
  });

  test('no amount, or several: Gemini reads the sentence, and known words still pick the category', () async {
    ai.notes = <AiNote>[const AiNote(title: 'cà phê', kind: CategoryKind.expense, amount: 50000, category: 'Du lịch')];
    final NoteCard card = (await read('coffee fifty thousand')).single;

    expect((card.entry.amount, card.entry.title, card.category?.id, card.byGemini), (50000, 'Cà phê', 'coffee', true));
    expect(ai.names?.expense, isNot(contains(categories.firstWhere((Category c) => c.id == DefaultCategories.otherId).name)));
    await read('2 ly 25k tổng 50k');
    expect(ai.sentences.length, 2);
  });

  test('an error, a refusal or an empty answer keeps the phone\'s own cards', () async {
    ai.error = Exception('429');
    expect((await read('phở 45k, trà đá 5k')).map((NoteCard c) => c.entry.amount), <int>[45000, 5000]);
    ai.error = null;
    expect((await read('phở 45k, trà đá 5k')).map((NoteCard c) => c.byGemini), <bool>[false, false]);
  });

  test('a failed category question is asked again later', () async {
    ai.error = Exception('offline');
    expect((await read('xyz abc 45k')).single.category?.id, DefaultCategories.otherId);
    ai
      ..error = null
      ..category = categories.first.name;
    expect((await read('xyz abc 45k')).single.category?.id, categories.first.id);
  });

  testWidgets('a silent Gemini is given up on after 8 seconds', (WidgetTester tester) async {
    bool done = false;

    ai.silent = true;
    unawaited(
      AiAsk.orNull('note', AiWait.note, () => ai.readNote('x', today: now, categories: (expense: <String>[], income: <String>[]))).then((List<AiNote>? answer) {
        done = answer == null;
      }),
    );
    await tester.pump(const Duration(seconds: 7));
    expect(done, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(done, isTrue);
  });

  test('without the user\'s yes there is no gateway, and the phone\'s cards stay', () async {
    final QuickNoteReader alone = QuickNoteReader(advisor: CategoryAdvisor(LocalTransactionRepository(db), () => null), categories: reader.categories, ai: () => null);

    expect((await alone.refine('xyz', now, await alone.onPhone('xyz', now))).single.entry.amount, isNull);
    expect(ai.calls, 0);
  });
}
