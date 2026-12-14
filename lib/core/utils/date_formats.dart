import 'package:intl/intl.dart';

/// Every date and time the UI shows, in one place, so each screen writes them the same way.
abstract final class AppDateFormats {
  /// 14/12/2026
  static final DateFormat day = DateFormat('dd/MM/yyyy');

  /// 14/12, where the year goes without saying.
  static final DateFormat dayShort = DateFormat('dd/MM');

  /// 14/12/26, where a full date must fit a narrow chip.
  static final DateFormat dayCompact = DateFormat('dd/MM/yy');

  /// 21:33
  static final DateFormat time = DateFormat('HH:mm');

  /// 14/12 · 21:33
  static final DateFormat dayTime = DateFormat('dd/MM · HH:mm');
}
