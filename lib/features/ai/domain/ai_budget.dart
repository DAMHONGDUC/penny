/// How often one phone may ask Gemini: the free quota is shared by every user, so nobody may spend it by tapping Send over and over.
/// Kept in memory only; the limit per user set in the Firebase project is what holds against a modified app.
final class AiBudget {
  AiBudget({DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Far above real use: a note every few seconds, and a long evening of catching up.
  static const int perMinute = 10;
  static const int perHour = 60;

  final DateTime Function() _now;
  final List<DateTime> _asked = <DateTime>[];

  /// Counts one question, or throws [AiBudgetSpent] when it is one too many; a refused one is not counted.
  void take() {
    final DateTime now = _now();

    _asked.removeWhere((DateTime at) => now.difference(at) >= const Duration(hours: 1));
    final int lastMinute = _asked.where((DateTime at) => now.difference(at) < const Duration(minutes: 1)).length;

    if (lastMinute >= perMinute || _asked.length >= perHour) throw const AiBudgetSpent();
    _asked.add(now);
  }
}

/// Too many questions in a short time; the phone's own reading is used.
final class AiBudgetSpent implements Exception {
  const AiBudgetSpent();

  @override
  String toString() => 'AiBudgetSpent: over ${AiBudget.perMinute} a minute or ${AiBudget.perHour} an hour';
}
