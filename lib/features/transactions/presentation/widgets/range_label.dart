import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formats.dart';
import '../../../../core/utils/date_spans.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../l10n/app_localizations.dart';

/// How a picked span reads on a chip, the same on Transactions and Statistics.
abstract final class RangeLabel {

  /// A whole month or year reads as its name, one day as itself, any other span as its first and last day.
  static String of(AppLocalizations l10n, DateTime start, DateTime end) {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final int? year = DateSpans.yearOf(start, end, today);
    final DateTime? month = DateSpans.monthOf(start, end, today);

    if (year != null) return l10n.rangeYear('$year');
    if (month != null) return RangeLabel.month(l10n, MonthUtils.keyOf(month));
    if (DateUtils.isSameDay(start, end)) return AppDateFormats.dayShort.format(start);

    return '${AppDateFormats.dayShort.format(start)} – ${AppDateFormats.dayShort.format(end)}';
  }

  /// The month on show, with its year only when it is not this year.
  static String month(AppLocalizations l10n, String monthKey) {
    final DateTime start = MonthUtils.startOf(monthKey);
    final String name = l10n.homeMonth(start.month);

    return start.year == DateTime.now().year ? name : '$name · ${start.year}';
  }
}
