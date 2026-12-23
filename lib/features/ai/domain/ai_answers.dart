import 'dart:convert';

import '../../../core/utils/amount_input_formatter.dart';
import '../../categories/domain/enums/category_enums.dart';
import 'ai_gateway.dart';

/// Turns Gemini's JSON into values Penny can trust: anything out of range, in the future or not on offer is dropped.
abstract final class AiAnswers {
  static const int maxNotes = 10;
  static const int maxTitle = 80;
  static const int maxItems = 8;
  static const String none = 'none';

  /// Older than this is a misread year.
  static const int _maxYears = 5;
  static final RegExp _day = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final RegExp _time = RegExp(r'^(\d{1,2}):(\d{2})');
  static final RegExp _spaces = RegExp(r'\s+');

  static List<AiNote> notes(String? answer, {required DateTime today, required AiCategoryNames categories}) {
    final Object? list = _object(answer)['transactions'];

    if (list is! List<Object?>) throw const AiAnswerException('no list of transactions');

    return <AiNote>[
      for (final Object? item in list.take(maxNotes))
        if (item is Map<String, Object?>) _note(item, today, categories),
    ];
  }

  static String? category(String? answer, List<String> names) => _named(_object(answer)['category'], names);

  static AiBill bill(String? answer, {required DateTime today, required AiCategoryNames categories}) {
    final Map<String, Object?> bill = _object(answer);
    final Object? items = bill['items'];

    return AiBill(
      shop: _text(bill['shop']),
      total: _amount(bill['total']),
      category: _named(bill['category'], categories.expense),
      day: _date(bill['date'], today),
      time: _clock(bill['time']),
      items: items is List<Object?> ? items.map(_text).nonNulls.take(maxItems).toList() : const <String>[],
    );
  }

  static AiNote _note(Map<String, Object?> item, DateTime today, AiCategoryNames categories) {
    final CategoryKind kind = item['kind'] == CategoryKind.income.name ? CategoryKind.income : CategoryKind.expense;

    return AiNote(
      title: _text(item['title']) ?? '',
      kind: kind,
      amount: _amount(item['amount']),
      category: _named(item['category'], kind == CategoryKind.income ? categories.income : categories.expense),
      day: _date(item['date'], today),
      time: _clock(item['time']),
    );
  }

  static Map<String, Object?> _object(String? answer) {
    if (answer == null || answer.isEmpty) throw const AiAnswerException('empty answer');
    Object? decoded;

    try {
      decoded = jsonDecode(answer);
    } on FormatException {
      // The original message quotes the answer, which quotes the user: it must not reach a log.
      throw const AiAnswerException('not JSON');
    }

    return decoded is Map<String, Object?> ? decoded : throw const AiAnswerException('not a JSON object');
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final String text = value.replaceAll(_spaces, ' ').trim();

    return text.isEmpty ? null : (text.length > maxTitle ? text.substring(0, maxTitle).trim() : text);
  }

  static int? _amount(Object? value) => value is num && value.isFinite && value >= 1 && value <= AmountInputFormatter.maxAmount ? value.round() : null;

  static String? _named(Object? value, List<String> names) {
    if (value is! String || value == none) return null;
    final String wanted = value.trim().toLowerCase();

    return names.where((String name) => name.trim().toLowerCase() == wanted).firstOrNull;
  }

  static DateTime? _date(Object? value, DateTime today) {
    final RegExpMatch? m = value is String ? _day.firstMatch(value.trim()) : null;

    if (m == null) return null;
    final DateTime day = DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    // DateTime rolls 31/02 over to March; that was no real day.
    final bool real = day.month == int.parse(m[2]!) && day.day == int.parse(m[3]!);

    return real && !day.isAfter(today) && day.year >= today.year - _maxYears ? day : null;
  }

  static ({int hour, int minute})? _clock(Object? value) {
    final RegExpMatch? m = value is String ? _time.firstMatch(value.trim()) : null;

    if (m == null) return null;
    final (int hour, int minute) = (int.parse(m[1]!), int.parse(m[2]!));

    return hour > 23 || minute > 59 ? null : (hour: hour, minute: minute);
  }
}
