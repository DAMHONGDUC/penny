import 'text_fold.dart';

/// Words matched with their accents, since one word means "I" with one accent and "evening" with another; without them only when the whole sentence has none.
abstract final class Accents {
  static bool same(String raw, String word, {required bool plain}) => raw.toLowerCase() == word || (plain && raw.toLowerCase() == TextFold.fold(word));

  static bool any(String raw, Iterable<String> words, {required bool plain}) => words.any((String word) => same(raw, word, plain: plain));

  /// What [words] gives for [raw], or null.
  static T? of<T extends Object>(Map<String, T> words, String raw, {required bool plain}) {
    for (final MapEntry<String, T> entry in words.entries) {
      if (same(raw, entry.key, plain: plain)) return entry.value;
    }

    return null;
  }

  /// [words] folded, as the choices of a pattern.
  static String pattern(Iterable<String> words) => words.map(TextFold.fold).toSet().join('|');
}
