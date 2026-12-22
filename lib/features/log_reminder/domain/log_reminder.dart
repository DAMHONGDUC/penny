/// The parts of the day a nudge covers, around when people shop and eat.
enum LogSlot {
  morning(8 * 60 + 30),
  noon(12 * 60 + 30),
  evening(19 * 60);

  const LogSlot(this.defaultMinutes);

  /// Minutes after midnight, until the user picks another time.
  final int defaultMinutes;
}

/// One nudge: whether it is on, and its time in minutes after midnight.
typedef LogNudge = ({bool on, int minutes});

/// The daily nudges to write down spending: a master switch over one nudge per [LogSlot].
final class LogReminder {
  const LogReminder({required this.on, required this.nudges});

  final bool on;
  final Map<LogSlot, LogNudge> nudges;

  LogNudge of(LogSlot slot) => nudges[slot] ?? (on: true, minutes: slot.defaultMinutes);

  LogReminder copyWith({bool? on}) => LogReminder(on: on ?? this.on, nudges: nudges);

  LogReminder withNudge(LogSlot slot, LogNudge nudge) => LogReminder(on: on, nudges: <LogSlot, LogNudge>{...nudges, slot: nudge});

  /// When [slot] next fires after [now], then every day at that time; null while it or the master switch is off.
  DateTime? nextAt(LogSlot slot, DateTime now) {
    final LogNudge nudge = of(slot);

    if (!on || !nudge.on) return null;
    final DateTime today = DateTime(now.year, now.month, now.day, 0, nudge.minutes);

    return today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1, 0, nudge.minutes);
  }
}
