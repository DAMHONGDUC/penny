import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_spans.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../l10n/app_localizations.dart';
import 'date_range_sheet.dart';
import 'filter_tag.dart';
import 'range_label.dart';

/// The one date filter of the app: a chip naming the span that opens [DateRangeSheet]; Home, Transactions and Statistics all use it.
class DateFilterChip extends StatelessWidget {
  const DateFilterChip({super.key, required this.range, required this.monthKey, required this.onChanged, this.modes = DateRangeMode.values});

  /// First and last day picked; null shows [monthKey], the month on show.
  final (DateTime, DateTime)? range;
  final String monthKey;

  /// The picked span, or null after Đặt lại.
  final ValueChanged<(DateTime, DateTime)?> onChanged;

  /// The ways to pick on offer; Home takes whole months only, as its budget is monthly.
  final List<DateRangeMode> modes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (DateTime, DateTime)? picked = range;

    return FilterTag(
      label: picked == null ? RangeLabel.month(l10n, monthKey) : RangeLabel.of(l10n, picked.$1, picked.$2),
      active: picked != null,
      onTap: () => pick(context, range: picked, monthKey: monthKey, onChanged: onChanged, modes: modes),
    );
  }

  /// Opens the sheet and reports what was picked; the filter sheet's day row calls it too.
  static Future<void> pick(
    BuildContext context, {
    required (DateTime, DateTime)? range,
    required String monthKey,
    required ValueChanged<(DateTime, DateTime)?> onChanged,
    List<DateRangeMode> modes = DateRangeMode.values,
  }) async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime month = MonthUtils.startOf(monthKey);
    // With whole months only, the month on show is already the pick.
    final (DateTime, DateTime)? initial = range ?? (modes.contains(DateRangeMode.days) ? null : DateSpans.month(month.year, month.month, today));
    final DateTimeRange? picked = await DateRangeSheet.show(
      context,
      modes: modes,
      onClear: () => onChanged(null),
      initial: initial == null ? null : DateTimeRange(start: initial.$1, end: initial.$2),
      opensOn: initial == null ? month : null,
    );

    if (picked == null) return;
    onChanged((picked.start, picked.end));
  }
}
