/// All month arithmetic. A month is keyed `yyyy-MM` in local time.
final class MonthUtils {
  static String keyOf(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');

    return '${date.year}-$month';
  }

  static String currentKey() => keyOf(DateTime.now());

  static DateTime startOf(String key) {
    final List<String> parts = key.split('-');

    return DateTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  /// First instant of the month after [key]; ranges are `[startOf, endOf)`.
  static DateTime endOf(String key) {
    final DateTime start = startOf(key);

    return DateTime(start.year, start.month + 1);
  }

  static String next(String key) => keyOf(endOf(key));

  static String previous(String key) {
    final DateTime start = startOf(key);

    return keyOf(DateTime(start.year, start.month - 1));
  }
}
