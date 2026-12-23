import '../constants/vietnamese_text.dart';

/// Vietnamese text compared without its accents.
abstract final class TextFold {
  static final Map<String, String> _plain = <String, String>{
    for (final MapEntry<String, String> entry in VietnameseText.accents.entries)
      for (final String accented in entry.value.split('')) accented: entry.key,
  };

  /// Accents written as marks of their own (text read off a picture, some keyboards).
  static final RegExp _marks = RegExp('[\u0300-\u036f]');
  static final RegExp _notWord = RegExp(r'[^\p{L}\p{N}&.]+|\.(?!\p{L})', unicode: true);

  /// Lower case with no accents, one character for each of [text]'s, so a position in one is the same in the other.
  static String fold(String text) => text.split('').map((String c) {
    final String lower = c.toLowerCase();

    return _plain[lower] ?? (lower.length == 1 ? lower : c);
  }).join();

  /// Typed with no accent at all.
  static bool isPlain(String text) => text.toLowerCase() == fold(text);

  /// [text] in lower-case words, accents kept, punctuation dropped.
  static List<String> words(String text) => text.replaceAll(_marks, '').toLowerCase().split(_notWord).where((String w) => w.isNotEmpty).toList();

  /// [text]'s words with no accents; what titles are compared by.
  static List<String> foldedWords(String text) => words(text).map(fold).toList();

  /// Where [phrase] first stands in [words] as whole words, or -1. Words typed with no accent at all match accented ones;
  /// once any is typed with an accent, every one must match exactly.
  static int indexOf(List<String> words, List<String> phrase) {
    if (phrase.isEmpty) return -1;
    final bool plain = words.every((String w) => w == fold(w));
    final List<String> wanted = plain ? phrase.map(fold).toList() : phrase;

    for (int start = 0; start + wanted.length <= words.length; start++) {
      if (<int>[for (int i = 0; i < wanted.length; i++) i].every((int i) => words[start + i] == wanted[i])) return start;
    }

    return -1;
  }
}
