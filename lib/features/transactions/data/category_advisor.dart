import 'dart:async';

import '../../../core/logging/app_logger.dart';
import '../../../core/penny_text_thinking/penny_text_thinking.dart';
import '../../ai/domain/ai_ask.dart';
import '../../ai/domain/ai_gateway.dart';
import '../../categories/data/default_categories.dart';
import '../../categories/domain/entities/category.dart';
import '../domain/category_predictor.dart';
import '../domain/entities/transaction_record.dart';
import '../domain/repositories/transaction_repository.dart';

/// Which category a title belongs to, for every screen that suggests one: the user's history, then known words, then Gemini.
final class CategoryAdvisor {
  CategoryAdvisor(this._repository, this._ai);

  final TransactionRepository _repository;

  /// Read at each question, as the user may switch Gemini off at any time.
  final AiGateway? Function() _ai;

  /// Gemini's answers by title and names, kept until the app closes, so one title is asked once.
  final Map<String, Future<({String? name})?>> _answers = <String, Future<({String? name})?>>{};

  /// The year of transactions predictions are read from; empty when they cannot be loaded, as only hints are lost.
  Future<List<TransactionRecord>> history() async {
    final DateTime now = DateTime.now();

    try {
      return await _repository.listBetween(now.subtract(CategoryPredictor.lookBack), now);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'category/loadHints', 'could not load the category suggestions', error, stackTrace);

      return const <TransactionRecord>[];
    }
  }

  /// The phone's own pick, or null. "Unknown" is never one: having filed something there teaches nothing.
  Category? onPhone(String title, {required List<TransactionRecord> history, required List<Category> categories, required DateTime at, int? amount}) =>
      CategoryPredictor.predict(title: title, history: history, categories: _offered(categories), at: at, amount: amount);

  /// True when Gemini may be asked about [title].
  bool canAsk(String title) => _ai() != null && TextFold.words(title).isNotEmpty;

  /// True when [ask] has its answer already, so there is nothing to wait for.
  bool knows(String title, List<Category> categories) => _answers.containsKey(_key(title, _offered(categories)));

  /// Gemini's pick, or null when it has none, cannot be asked or does not answer.
  Future<Category?> ask(String title, List<Category> categories) async {
    final AiGateway? ai = _ai();
    final List<Category> offered = _offered(categories);

    if (ai == null || !canAsk(title) || offered.isEmpty) return null;
    final String key = _key(title, offered);
    final ({String? name})? answer = await (_answers[key] ??= AiAsk.orNull('category', AiWait.note, () async {
      return (name: await ai.pickCategory(title.trim(), <String>[for (final Category c in offered) c.name]));
    }));

    // No answer at all is worth another try later; "none fits" is an answer.
    if (answer == null) unawaited(_answers.remove(key));

    return named(answer?.name, offered);
  }

  static Category? named(String? name, List<Category> categories) => name == null ? null : _offered(categories).where((Category c) => c.name == name).firstOrNull;

  /// The names Gemini may pick from.
  static List<String> names(List<Category> categories) => <String>[for (final Category c in _offered(categories)) c.name];

  static List<Category> _offered(List<Category> categories) => categories.where((Category c) => !DefaultCategories.catchAllIds.contains(c.id)).toList();

  /// A renamed or new category makes it a new question.
  static String _key(String title, List<Category> offered) => '${TextFold.words(title).join(' ')}|${Object.hashAll(<String>[for (final Category c in offered) c.name])}';
}
