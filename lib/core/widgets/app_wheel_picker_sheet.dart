import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoPicker, DatePickerDateOrder;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_bottom_actions.dart';
import 'app_button.dart';
import 'app_presenters.dart';

/// A bottom sheet with scroll wheels for every date, time and day-of-month pick on create and detail screens.
/// Nothing changes until Save; Cancel or a swipe down keeps the old value.
class AppWheelPickerSheet extends StatefulWidget {
  const AppWheelPickerSheet._({required this.title, required this.mode, required this.initial, this.first, this.last});

  final String title;
  final CupertinoDatePickerMode mode;
  final DateTime initial;
  final DateTime? first;
  final DateTime? last;

  /// Hour and minute wheels, 24-hour.
  static Future<TimeOfDay?> time(BuildContext context, {required String title, required TimeOfDay initial}) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await AppSheet(
      child: AppWheelPickerSheet._(
        title: title,
        mode: CupertinoDatePickerMode.time,
        initial: DateTime(now.year, now.month, now.day, initial.hour, initial.minute),
      ),
    ).show<DateTime>(context);

    return picked == null ? null : TimeOfDay(hour: picked.hour, minute: picked.minute);
  }

  /// Day, month and year wheels, between [first] and [last].
  static Future<DateTime?> date(
    BuildContext context, {
    required String title,
    required DateTime initial,
    required DateTime first,
    required DateTime last,
  }) async {
    final DateTime start = DateUtils.dateOnly(initial.isBefore(first) ? first : (initial.isAfter(last) ? last : initial));
    final DateTime? picked = await AppSheet(
      child: AppWheelPickerSheet._(
        title: title,
        mode: CupertinoDatePickerMode.date,
        initial: start,
        first: DateUtils.dateOnly(first),
        last: DateUtils.dateOnly(last),
      ),
    ).show<DateTime>(context);

    return picked == null ? null : DateUtils.dateOnly(picked);
  }

  /// One wheel of days 1–31, for a day that repeats every month (a bill's due day); [label] words each row, such as "Day 5".
  static Future<int?> dayOfMonth(BuildContext context, {required String title, required int? initial, required String Function(int day) label}) => AppSheet(
    child: _DayOfMonthWheel(title: title, initial: initial ?? 1, label: label),
  ).show<int>(context);

  @override
  State<AppWheelPickerSheet> createState() => _AppWheelPickerSheetState();
}

class _AppWheelPickerSheetState extends State<AppWheelPickerSheet> {
  late DateTime _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.title, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h16),
        SizedBox(
          height: AppSpacing.wheelPicker,
          child: CupertinoDatePicker(
            initialDateTime: widget.initial,
            minimumDate: widget.first,
            maximumDate: widget.last,
            mode: widget.mode,
            use24hFormat: true,
            dateOrder: DatePickerDateOrder.dmy,
            onDateTimeChanged: (DateTime value) => _value = value,
          ),
        ),
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
            AppButton(label: l10n.commonSave, onPressed: () => Navigator.of(context).pop(_value)),
          ],
        ),
      ],
    );
  }
}

/// Days 1–31 on one wheel, framed like the date and time wheels above.
class _DayOfMonthWheel extends StatefulWidget {
  const _DayOfMonthWheel({required this.title, required this.initial, required this.label});

  static const int days = 31;

  final String title;
  final int initial;
  final String Function(int day) label;

  @override
  State<_DayOfMonthWheel> createState() => _DayOfMonthWheelState();
}

class _DayOfMonthWheelState extends State<_DayOfMonthWheel> {
  late int _day = widget.initial.clamp(1, _DayOfMonthWheel.days);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.title, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h16),
        SizedBox(
          height: AppSpacing.wheelPicker,
          child: CupertinoPicker(
            itemExtent: AppSpacing.touchTarget,
            scrollController: FixedExtentScrollController(initialItem: _day - 1),
            onSelectedItemChanged: (int index) => _day = index + 1,
            children: <Widget>[
              for (int day = 1; day <= _DayOfMonthWheel.days; day++) Center(child: Text(widget.label(day), style: AppTypography.body(palette))),
            ],
          ),
        ),
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
            AppButton(label: l10n.commonSave, onPressed: () => Navigator.of(context).pop(_day)),
          ],
        ),
      ],
    );
  }
}
