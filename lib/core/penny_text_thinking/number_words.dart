import '../constants/vietnamese_text.dart';
import 'accents.dart';
import 'spans.dart';
import 'text_fold.dart';

/// A word or a figure of a sentence, and whether only spaces stand between it and the one before.
typedef _Token = ({String raw, int start, int end, bool joined, bool broken});

/// Amounts written or spoken in words: "nam muoi nghin", "hai trieu ruoi", "5 chuc", "trieu hai".
/// The grammar follows Duckling (BSD) and NeMo (Apache-2.0); amounts in figures alone are left to `AmountReader`.
final class NumberWords {
  NumberWords._(this._tokens, {required this.plain});

  static const int _thousand = 1000;
  static const int _million = 1000000;
  static final RegExp _word = RegExp(r'\p{L}+|\d+', unicode: true);
  static final RegExp _figure = RegExp(r'^\d+$');
  static final RegExp _notSpace = RegExp(r'\S');
  static final RegExp _grouping = RegExp(r'[.,/]');

  final List<_Token> _tokens;
  final bool plain;

  /// Every amount in [text], too large ones included, so that no part of one is read as a smaller amount.
  static List<Found<int>> find(String text, {required bool plain}) {
    final NumberWords reader = NumberWords._(_split(text), plain: plain);
    final List<Found<int>> found = <Found<int>>[];
    int at = 0;

    while (at < reader._tokens.length) {
      final (int value, int next)? run = reader._amount(at);

      if (run == null) {
        at++;
        continue;
      }
      if (reader._inWords(at, run.$2)) found.add((value: run.$1, start: reader._tokens[at].start, end: reader._tokens[run.$2 - 1].end));
      at = run.$2;
    }

    return found.isEmpty ? reader._slang(TextFold.foldedWords(text)) : found;
  }

  static List<_Token> _split(String text) {
    final List<_Token> tokens = <_Token>[];

    for (final RegExpMatch m in _word.allMatches(text)) {
      final String gap = tokens.isEmpty ? '' : text.substring(tokens.last.end, m.start);
      // A piece of "45.000" or "20/12" is no figure of its own.
      final bool broken =
          _figure.hasMatch(m[0]!) &&
          ((m.start > 0 && _grouping.hasMatch(text[m.start - 1])) || (m.end + 1 < text.length && _grouping.hasMatch(text[m.end]) && _figure.hasMatch(text[m.end + 1])));

      tokens.add((raw: m[0]!, start: m.start, end: m.end, joined: tokens.isNotEmpty && !_notSpace.hasMatch(gap), broken: broken));
    }

    return tokens;
  }

  /// The token at [at] when it carries on the run that began at [from].
  String? _at(int at, int from) => at < _tokens.length && (at == from || _tokens[at].joined) && !_tokens[at].broken ? _tokens[at].raw : null;

  bool _is(int at, int from, Iterable<String> words) => switch (_at(at, from)) {
    final String raw => Accents.any(raw, words, plain: plain),
    null => false,
  };

  int? _digit(int at, int from, {bool after = false}) {
    final String? raw = _at(at, from);

    if (raw == null) return null;
    if (_figure.hasMatch(raw)) return raw.length == 1 ? int.parse(raw) : null;

    return Accents.of(VietnameseText.noteDigits, raw, plain: plain) ?? (after ? Accents.of(VietnameseText.noteDigitEnds, raw, plain: plain) : null);
  }

  int? _scale(int at, int from) {
    final String? raw = _at(at, from);
    final int? scale = raw == null ? null : Accents.of(VietnameseText.noteScales, raw, plain: plain);
    final String? next = _at(at + 1, from);
    // "3 cu khoai" is food.
    final bool root = scale == _million && next != null && TextFold.fold(raw!) == 'cu' && VietnameseText.noteRoots.split('|').any((String r) => r.split(' ').first == TextFold.fold(next));

    return root ? null : scale;
  }

  /// Nothing said goes on after [at]: the end, a comma, "va", or the word for money.
  bool _ends(int at) =>
      at >= _tokens.length || !_tokens[at].joined || TextFold.fold(_tokens[at].raw) == VietnameseText.noteAnd || Accents.same(_tokens[at].raw, VietnameseText.noteMoneyWord, plain: plain);

  bool _figureBefore(int at) => at > 0 && _tokens[at].joined && _figure.hasMatch(_tokens[at - 1].raw);

  /// The amount that begins at [from] and the token after it.
  (int, int)? _amount(int from) {
    int total = 0;
    int last = 0;
    int at = from;

    while (true) {
      (int, int)? group = _group(at, from);

      // "trieu ruoi", "trieu hai": the one is left out.
      if (group == null && at == from && (_scale(at, from) ?? 0) >= _million && !_figureBefore(at) && (_is(at + 1, from, VietnameseText.noteHalves) || _tail(at + 1, from) != null)) {
        group = (1, at);
      }
      if (group == null) break;
      final (int value, int next) = group;
      final int? tenth = _is(next, from, VietnameseText.notePoint) ? _digit(next + 1, from) : null;
      final int unit = tenth == null ? next : next + 2;
      final int? scale = _scale(unit, from);

      if (scale != null && (last == 0 || scale < last) && (tenth == null || scale >= _million)) {
        total += value * scale + (tenth ?? 0) * scale ~/ 10;
        last = scale;
        at = unit + 1;
        if (_is(at, from, VietnameseText.noteHalves)) return (total + scale ~/ 2, at + 1);
        if (_tail(at, from) case final int digit) return (total + digit * scale ~/ 10, at + 1);
        continue;
      }
      final bool hundreds = value >= 100;

      // "hai nghin nam tram" adds dong; "mot trieu hai tram" and a lone "hai tram" mean thousands.
      if (last == _thousand && (hundreds || _is(at + 1, from, const <String>[VietnameseText.noteHundredWord]))) return (total + value, next);
      if (last >= _million && (hundreds || value >= 10) && _ends(next)) return (total + value * _thousand, next);
      if (last >= _million && hundreds && !_measured(next)) return (total + value * _thousand, next);
      if (last == 0 && (hundreds || _is(next - 1, from, const <String>[VietnameseText.noteDozen])) && !_figure.hasMatch(_tokens[next - 1].raw) && _ends(next)) return (value * _thousand, next);
      if (last == 0 && hundreds && next - from > 1 && _ends(next)) return (value * _thousand, next);
      break;
    }

    return last == 0 ? null : (total, at);
  }

  bool _measured(int at) => at < _tokens.length && VietnameseText.noteMeasures.split('|').contains(TextFold.fold(_tokens[at].raw));

  /// The lone digit that ends "mot trieu hai", when nothing it could count follows.
  int? _tail(int at, int from) {
    final int? digit = _digit(at, from, after: true);

    return digit != null && digit > 0 && _ends(at + 1) ? digit : null;
  }

  /// A number under a thousand at [at], and the token after it.
  (int, int)? _group(int at, int from) {
    const List<String> hundred = <String>[VietnameseText.noteHundredWord];
    final int? first = _digit(at, from);
    int next = at;
    int value = 0;

    if (first != null && _is(at + 1, from, hundred)) {
      value = first * 100;
      next = at + 2;
    } else if (at == from && _is(at, from, hundred) && !_figureBefore(at) && (_scale(at + 1, from) != null || _is(at + 1, from, VietnameseText.noteHalves) || _tail(at + 1, from) != null)) {
      // "tram nghin", "tram ruoi", "tram hai".
      value = 100;
      next = at + 1;
    } else {
      return _underHundred(at, from);
    }
    if (_is(next, from, VietnameseText.noteHalves)) return (value + 50, next + 1);
    if (_is(next, from, VietnameseText.noteOdd)) {
      final int? odd = _digit(next + 1, from, after: true);

      if (odd != null) return (value + odd, next + 2);
    }
    final int? digit = _digit(next, from, after: true);

    // "tram hai" is 120, and so is "tram hai nghin" as people say it.
    if (digit != null && digit > 0 && (_ends(next + 1) || _scale(next + 1, from) == _thousand)) return (value + digit * 10, next + 1);
    if (digit != null || _is(next, from, VietnameseText.noteTens) || _figure.hasMatch(_at(next, from) ?? '')) {
      final (int, int)? rest = _underHundred(next, from);

      // A lone digit that something else follows counts that: "hai tram 2 cai".
      if (rest != null && rest.$1 >= 10) return (value + rest.$1, rest.$2);
    }

    return (value, next);
  }

  (int, int)? _underHundred(int at, int from) {
    final String? raw = _at(at, from);

    if (raw == null) return null;
    if (_figure.hasMatch(raw) && raw.length > 1) return raw.length <= 3 && !raw.startsWith('0') ? (int.parse(raw), at + 1) : null;
    if (_is(at, from, const <String>[VietnameseText.noteTen])) return _withDigit(10, at + 1, from);
    if (at == from && _is(at, from, const <String>[VietnameseText.noteDozen]) && !_figureBefore(at) && _scale(at + 1, from) != null) return (10, at + 1);
    final int? digit = _digit(at, from);

    if (digit == null || digit == 0) return null;
    if (_is(at + 1, from, VietnameseText.noteTens)) return _withDigit(digit * 10, at + 2, from);
    if (_is(at + 1, from, const <String>[VietnameseText.noteDozen])) return (digit * 10, at + 2);
    final String? ending = _at(at + 1, from);
    final int? end = ending == null ? null : Accents.of(VietnameseText.noteDigitEnds, ending, plain: plain);

    // "hai lam nghin"; typed with no accents its end may be the word "from", so only a scale right after settles it.
    return end != null && _scale(at + 2, from) != null ? (digit * 10 + end, at + 2) : (digit, at + 1);
  }

  (int, int) _withDigit(int tens, int at, int from) {
    final int? digit = _digit(at, from, after: true);

    return digit == null || digit == 0 ? (tens, at) : (tens + digit, at + 1);
  }

  /// Whether the run needs this reader: a figure in words, or "1 trieu 2 tram", which the figure patterns would split in two.
  bool _inWords(int from, int to) {
    final List<String> run = <String>[for (int i = from; i < to; i++) _tokens[i].raw];
    final int figures = run.where(_figure.hasMatch).length;
    final bool hundred = run.any((String raw) => Accents.same(raw, VietnameseText.noteHundredWord, plain: plain));

    return !_figure.hasMatch(run.first) ||
        (hundred && figures > 1) ||
        run.any(
          (String raw) =>
              Accents.any(raw, <String>[...VietnameseText.noteDigits.keys, ...VietnameseText.noteTens, ...VietnameseText.noteOdd, VietnameseText.noteDozen], plain: plain) ||
              (Accents.of(VietnameseText.noteScales, raw, plain: plain) ?? 0) > _million,
        );
  }

  /// "5 lit", "hai xi" are hundreds of thousands, unless the sentence is about something poured.
  List<Found<int>> _slang(List<String> folded) {
    if (folded.any(VietnameseText.noteLiquids.contains)) return const <Found<int>>[];

    return <Found<int>>[
      for (int at = 0; at < _tokens.length; at++)
        if (_digit(at, at) case final int digit when digit > 0 && _is(at + 1, at, VietnameseText.noteSlangHundred))
          if (_is(at + 2, at, VietnameseText.noteHalves) ? 3 : 2 case final int taken when _ends(at + taken))
            (value: digit * 100 * _thousand + (taken == 3 ? 50 * _thousand : 0), start: _tokens[at].start, end: _tokens[at + taken - 1].end),
    ];
  }
}
