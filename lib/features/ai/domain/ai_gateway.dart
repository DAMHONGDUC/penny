import 'dart:typed_data';

import '../../categories/domain/enums/category_enums.dart';

/// The category names a question may carry, by kind; nothing else about the user goes with it.
typedef AiCategoryNames = ({List<String> expense, List<String> income});

/// One transaction Gemini read out of a sentence. A field it did not find is null, never a guess.
final class AiNote {
  const AiNote({required this.title, required this.kind, this.amount, this.category, this.day, this.time});

  final String title;
  final CategoryKind kind;
  final int? amount;

  /// One of the names it was given.
  final String? category;
  final DateTime? day;
  final ({int hour, int minute})? time;
}

/// What Gemini read off a bill photo; each field null when it is not on the paper.
final class AiBill {
  const AiBill({this.shop, this.total, this.category, this.day, this.time, this.items = const <String>[]});

  final String? shop;

  /// What was to pay, after any discount.
  final int? total;
  final String? category;
  final DateTime? day;
  final ({int hour, int minute})? time;
  final List<String> items;

  bool get isEmpty => shop == null && total == null && items.isEmpty;
}

/// Gemini answered with something that is not the asked-for JSON. Says no more, as the answer repeats the user's words.
final class AiAnswerException implements Exception {
  const AiAnswerException(this.reason);

  final String reason;

  @override
  String toString() => 'AiAnswerException: $reason';
}

/// The questions Penny asks Gemini. Each throws when there is no usable answer; callers fall back to the phone's own reading.
abstract interface class AiGateway {
  Future<List<AiNote>> readNote(String sentence, {required DateTime today, required AiCategoryNames categories});

  /// One of [names], or null when none fits.
  Future<String?> pickCategory(String title, List<String> names);

  /// [jpeg] is already small and carries no location.
  Future<AiBill> readBill(Uint8List jpeg, {required DateTime today, required AiCategoryNames categories});
}
