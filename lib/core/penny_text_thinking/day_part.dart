import '../constants/vietnamese_text.dart';
import 'accents.dart';

/// Morning to night: the usual hour of each (chrono's, MIT) and what it makes of an hour from 1 to 12.
enum DayPart {
  morning(9),
  noon(12),
  afternoon(15),
  evening(19),
  night(22);

  const DayPart(this.usual);

  /// The hour taken when only the part is said.
  final int usual;

  static final String pattern = Accents.pattern(VietnameseText.noteDayParts.keys);

  static DayPart? of(String raw, {required bool plain}) {
    final String? name = Accents.of(VietnameseText.noteDayParts, raw, plain: plain);

    return name == null ? null : values.byName(name);
  }

  /// [hour] on a 24-hour clock: 8 in the evening is 20, 2 at night stays 2.
  int hour24(int hour) {
    if (hour > 12) return hour;

    return switch (this) {
      morning => hour == 12 ? 0 : hour,
      noon => hour < 10 ? hour + 12 : hour,
      afternoon => hour == 12 ? hour : hour + 12,
      evening => hour == 12 ? 0 : hour + 12,
      night => hour == 12 ? 0 : (hour < 6 ? hour : hour + 12),
    };
  }
}
