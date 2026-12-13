import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode, DatePickerDateOrder;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_bottom_actions.dart';
import 'app_button.dart';
import 'app_presenters.dart';

/// A bottom sheet with scroll wheels — the same picker the transaction's date and time use — for a time of day or a
/// date. Nothing changes until Lưu; Huỷ or a swipe down keeps the old value.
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
      child: AppWheelPickerSheet._(title: title, mode: CupertinoDatePickerMode.time, initial: DateTime(now.year, now.month, now.day, initial.hour, initial.minute)),
    ).show<DateTime>(context);

    return picked == null ? null : TimeOfDay(hour: picked.hour, minute: picked.minute);
  }

  /// Day, month and year wheels, between [first] and [last].
  static Future<DateTime?> date(BuildContext context, {required String title, required DateTime initial, required DateTime first, required DateTime last}) async {
    final DateTime start = DateUtils.dateOnly(initial.isBefore(first) ? first : (initial.isAfter(last) ? last : initial));
    final DateTime? picked = await AppSheet(
      child: AppWheelPickerSheet._(title: title, mode: CupertinoDatePickerMode.date, initial: start, first: DateUtils.dateOnly(first), last: DateUtils.dateOnly(last)),
    ).show<DateTime>(context);

    return picked == null ? null : DateUtils.dateOnly(picked);
  }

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
