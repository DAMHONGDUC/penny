import 'dart:math' as math;

import '../../../core/constants/vietnamese_text.dart';
import '../../../core/penny_text_thinking/penny_text_thinking.dart';
import '../../categories/domain/entities/category.dart';
import 'entities/transaction_record.dart';

/// The category a title most likely belongs to, found on the phone: the user's own history first, then known words.
abstract final class CategoryPredictor {
  /// How far back the history is read.
  static const Duration lookBack = Duration(days: 365);

  /// A past transaction counts half as much for every span of this length since it.
  static const int _halfLifeDays = 90;

  /// Two titles closer than this are the same thing.
  static const double _alike = 0.7;

  /// A lone word this long names something ("highlands"); shorter ones are found in too many titles.
  static const int _tellingLetters = 5;

  /// Scores within this share of the best are a tie, settled by amount and time of day.
  static const double _tie = 0.9;

  static Category? predict({
    required String title,
    required List<TransactionRecord> history,
    required List<Category> categories,
    required DateTime at,
    int? amount,
  }) => fromHistory(title: title, history: history, categories: categories, at: at, amount: amount) ?? fromWords(title, categories);

  /// The category the user gave to alike titles, the newer ones weighing more.
  static Category? fromHistory({
    required String title,
    required List<TransactionRecord> history,
    required List<Category> categories,
    required DateTime at,
    int? amount,
  }) {
    final List<String> words = TextFold.foldedWords(title);

    if (words.isEmpty) return null;
    final Map<String, Category> byId = <String, Category>{for (final Category c in categories) c.id: c};
    final Map<String, double> scores = <String, double>{};
    final Map<String, double> closest = <String, double>{};

    for (final TransactionRecord past in history) {
      if (!byId.containsKey(past.categoryId)) continue;
      final double alike = _similarity(words, TextFold.foldedWords(past.title));

      if (alike < _alike) continue;
      final int days = math.max(0, at.difference(past.occurredAt).inDays);

      scores[past.categoryId] = (scores[past.categoryId] ?? 0) + alike * alike * math.pow(0.5, days / _halfLifeDays);
      closest[past.categoryId] = math.max(closest[past.categoryId] ?? 0, _closeness(past, amount, at));
    }
    if (scores.isEmpty) return null;
    final double best = scores.values.reduce(math.max);
    final List<String> tied = scores.keys.where((String id) => scores[id]! >= best * _tie).toList()
      ..sort((String a, String b) {
        final int byCloseness = closest[b]!.compareTo(closest[a]!);

        return byCloseness != 0 ? byCloseness : scores[b]!.compareTo(scores[a]!);
      });

    return byId[tied.first];
  }

  /// The category whose name or known word is in [title]; the longest one found wins, then the first in the title.
  static Category? fromWords(String title, List<Category> categories) {
    final List<String> words = TextFold.words(title);
    Category? best;
    int bestLength = 0;
    int bestAt = 0;

    for (final Category category in categories) {
      for (final String phrase in <String>[category.name, ...?VietnameseText.categoryWords[category.id]]) {
        final int at = TextFold.indexOf(words, TextFold.words(phrase));

        if (at < 0 || phrase.length < bestLength || (phrase.length == bestLength && at >= bestAt)) continue;
        best = category;
        bestLength = phrase.length;
        bestAt = at;
      }
    }

    return best;
  }

  /// 1 for the same words; one title inside the other counts as alike; else the share of words they have in common.
  static double _similarity(List<String> a, List<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final String left = a.join(' ');
    final String right = b.join(' ');

    if (left == right) return 1;
    final List<String> rest = <String>[...b];
    final int shared = a.where(rest.remove).length;
    final double dice = 2 * shared / (a.length + b.length);
    final String inner = left.length < right.length ? left : right;
    final String outer = left.length < right.length ? right : left;
    final bool telling = inner.contains(' ') || inner.length >= _tellingLetters;

    return telling && ' $outer '.contains(' $inner ') ? math.max(dice, _alike) : dice;
  }

  /// 0 to 1: how near [past]'s amount and hour are to this one's.
  static double _closeness(TransactionRecord past, int? amount, DateTime at) {
    final int gap = (past.occurredAt.hour * 60 + past.occurredAt.minute - at.hour * 60 - at.minute).abs();
    final double hour = 1 - math.min(gap, Duration.minutesPerDay - gap) / (Duration.minutesPerDay / 2);

    if (amount == null || amount <= 0 || past.amount <= 0) return hour / 2;

    return (hour + math.min(amount, past.amount) / math.max(amount, past.amount)) / 2;
  }
}
