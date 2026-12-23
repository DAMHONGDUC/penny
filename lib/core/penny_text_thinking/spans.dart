/// A value found in a text and the characters it takes up.
typedef Found<T> = ({T value, int start, int end});

/// What the readers share: where a word starts and ends, and blanking out what one of them has already read.
abstract final class Spans {
  static const String end = r'(?![a-z0-9])';
  static const String start = r'(?<![a-z0-9.,/])';

  /// [text] with what was found blanked out, so nothing is read twice and positions stay.
  static String blank(String text, Iterable<Found<Object>> found) {
    String rest = text;

    for (final Found<Object> f in found) {
      rest = rest.replaceRange(f.start, f.end, ' ' * (f.end - f.start));
    }

    return rest;
  }

  /// [text] blanked wherever [folded], the same text without accents, already is.
  static String mask(String text, String folded) => <String>[for (int i = 0; i < text.length; i++) folded[i] == ' ' ? ' ' : text[i]].join();
}
