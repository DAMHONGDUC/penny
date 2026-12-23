import '../../../core/logging/app_logger.dart';
import '../../../core/penny_text_thinking/penny_text_thinking.dart';
import '../../../core/utils/month_utils.dart';
import '../../ai/domain/ai_ask.dart';
import '../../ai/domain/ai_gateway.dart';
import '../../categories/data/default_categories.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/data/category_advisor.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../domain/note_card.dart';
import '../domain/note_entry.dart';

/// Turns a sentence into cards: the phone reads it first, and Gemini only helps with what the phone is not sure of.
final class QuickNoteReader {
  const QuickNoteReader({required this.advisor, required this.categories, required this.ai});

  final CategoryAdvisor advisor;

  /// The categories on offer in a month (`yyyy-MM`), by kind.
  final Future<List<Category>> Function(String month, CategoryKind kind) categories;
  final AiGateway? Function() ai;

  Future<List<NoteCard>> onPhone(String text, DateTime now) async {
    final List<TransactionRecord> history = await advisor.history();
    final List<NoteCard> cards = <NoteCard>[for (final SpendingEntry said in SpendingText.entries(text, now)) await _card(_entry(said), history)];

    AppLogger.info(LogFlow.quickNote, 'note/read', 'the phone read the sentence', <String, Object?>{'cards': cards.length, 'hard': isHard(cards)});

    return cards;
  }

  /// No amount, several amounts, or no category found: what Gemini is asked about.
  static bool isHard(List<NoteCard> cards) => cards.length != 1 || cards.single.entry.amount == null || (!cards.single.guessed && cards.single.entry.title.isNotEmpty);

  /// [cards] with Gemini's help; unchanged when it is off, slow, over its quota or makes no sense.
  Future<List<NoteCard>> refine(String text, DateTime now, List<NoteCard> cards) async {
    final AiGateway? gemini = ai();

    if (gemini == null || cards.isEmpty || !isHard(cards)) return cards;
    if (cards.every((NoteCard card) => card.entry.amount == null) && !SpendingText.mayHoldAmount(text)) {
      AppLogger.info(LogFlow.quickNote, 'note/skip', 'no figure or number word, so Gemini is not asked');

      return cards;
    }
    // Only the category is missing: ask for that alone, and keep the amount and day the phone is sure of.
    if (cards.length == 1 && cards.single.entry.amount != null) return <NoteCard>[await _withCategory(cards.single)];
    final AiCategoryNames names = (
      expense: CategoryAdvisor.names(await categories(MonthUtils.keyOf(now), CategoryKind.expense)),
      income: CategoryAdvisor.names(await categories(MonthUtils.keyOf(now), CategoryKind.income)),
    );
    final List<AiNote> notes = await AiAsk.orNull('note', AiWait.note, () => gemini.readNote(text, today: now, categories: names)) ?? const <AiNote>[];

    if (notes.isEmpty) return cards;
    final List<TransactionRecord> history = await advisor.history();

    return <NoteCard>[
      for (final AiNote note in notes) await _card(NoteEntry(title: _capital(note.title), kind: note.kind, at: _at(note, now), amount: note.amount), history, gemini: note),
    ];
  }

  Future<NoteCard> _withCategory(NoteCard card) async {
    final List<Category> offered = await categories(MonthUtils.keyOf(card.entry.at), card.entry.kind);
    final Category? picked = await advisor.ask(card.entry.title, offered);

    return picked == null ? card : NoteCard(entry: card.entry, category: picked, guessed: true, byGemini: true);
  }

  /// The user's habits and the known words come before Gemini's category.
  Future<NoteCard> _card(NoteEntry entry, List<TransactionRecord> history, {AiNote? gemini}) async {
    final List<Category> offered = await categories(MonthUtils.keyOf(entry.at), entry.kind);
    final Category? found =
        advisor.onPhone(entry.title, history: history, categories: offered, at: entry.at, amount: entry.amount) ?? CategoryAdvisor.named(gemini?.category, offered);
    final String unknown = DefaultCategories.catchAllOf(entry.kind);

    return NoteCard(entry: entry, category: found ?? offered.where((Category c) => c.id == unknown).firstOrNull ?? offered.firstOrNull, guessed: found != null, byGemini: gemini != null);
  }

  static NoteEntry _entry(SpendingEntry said) => NoteEntry(title: said.title, kind: said.isIncome ? CategoryKind.income : CategoryKind.expense, at: said.at, amount: said.amount);

  static String _capital(String title) => title.isEmpty ? title : title[0].toUpperCase() + title.substring(1);

  static DateTime _at(AiNote note, DateTime now) {
    final DateTime day = note.day ?? now;
    final DateTime at = DateTime(day.year, day.month, day.day, note.time?.hour ?? now.hour, note.time?.minute ?? now.minute);

    return at.isAfter(now) ? now : at;
  }
}
