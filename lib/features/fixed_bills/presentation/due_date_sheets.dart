import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_wheel_picker_sheet.dart';
import '../../../l10n/app_localizations.dart';

/// The day a repeating bill falls due, 1–31, on a scroll wheel; a day past a month's end lands on its last day.
/// Save returns the day; closing the sheet keeps the old one.
abstract final class DueDaySheet {
  static Future<int?> show(BuildContext context, {int? selected}) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppWheelPickerSheet.dayOfMonth(context, title: l10n.fixedDue, initial: selected, label: l10n.fixedBillDueDayValue);
  }
}

/// The one date a bill that does not repeat falls due, on the date wheels.
abstract final class DueDateSheet {
  /// How far ahead a one-off due date may be set.
  static const int yearsAhead = 5;

  /// Save returns the date; closing the sheet keeps the old one.
  static Future<DateTime?> show(BuildContext context, {DateTime? initial}) {
    final DateTime today = DateUtils.dateOnly(DateTime.now());

    return AppWheelPickerSheet.date(
      context,
      title: AppLocalizations.of(context).fixedDue,
      initial: initial ?? today,
      first: DateTime(today.year - 1),
      last: DateTime(today.year + yearsAhead, DateTime.december, 31),
    );
  }
}
