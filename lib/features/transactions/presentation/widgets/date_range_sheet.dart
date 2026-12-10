import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_bottom_actions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import 'month_header.dart';
import 'transaction_filter_sheet.dart';

/// How the range is being picked.
enum DateRangeMode { days, month, year }

/// Whole months and years as day ranges, cut at [today] so nothing reaches the future.
abstract final class DateSpans {
  static (DateTime, DateTime) month(int year, int month, DateTime today) => _cut(DateTime(year, month), DateTime(year, month + 1, 0), today);

  static (DateTime, DateTime) year(int year, DateTime today) => _cut(DateTime(year), DateTime(year, DateTime.december, 31), today);

  /// The month [start]–[end] covers exactly, or null.
  static DateTime? monthOf(DateTime start, DateTime end, DateTime today) =>
      start.day == 1 && month(start.year, start.month, today) == (start, end) ? start : null;

  /// The year [start]–[end] covers exactly, or null.
  static int? yearOf(DateTime start, DateTime end, DateTime today) =>
      start.month == DateTime.january && start.day == 1 && year(start.year, today) == (start, end) ? start.year : null;

  static (DateTime, DateTime) _cut(DateTime start, DateTime end, DateTime today) => (start, end.isAfter(today) ? today : end);
}

/// Days on a calendar with presets, or a whole month, or a whole year: the first tap sets the start, the second the end; pops the range.
class DateRangeSheet extends StatefulWidget {
  const DateRangeSheet({super.key, required this.initial, required this.firstDate, required this.lastDate, required this.onClear, this.opensOn});

  /// Short spans offered as presets, in days including today.
  static const int week = 7;
  static const int month = 30;

  final DateTimeRange? initial;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Drops the range; the sheet closes after it, as Reset does on the filter sheet.
  final VoidCallback onClear;

  /// Month the calendar shows first when there is no [initial] range.
  final DateTime? opensOn;

  /// Opens the sheet; null when it is closed without applying.
  static Future<DateTimeRange?> show(BuildContext context, {required VoidCallback onClear, DateTimeRange? initial, DateTime? opensOn}) {
    final DateTime today = DateUtils.dateOnly(DateTime.now());

    return AppSheet(
      child: DateRangeSheet(
        initial: initial,
        opensOn: opensOn,
        onClear: onClear,
        firstDate: DateTime(today.year - TransactionFilterSheet.yearsBack),
        lastDate: today,
      ),
    ).show<DateTimeRange>(context);
  }

  @override
  State<DateRangeSheet> createState() => _DateRangeSheetState();
}

class _DateRangeSheetState extends State<DateRangeSheet> {
  late DateTime? _start = widget.initial?.start;
  late DateTime? _end = widget.initial == null || widget.initial!.start == widget.initial!.end ? null : widget.initial!.end;
  late DateTime _month = DateTime(_opening.year, _opening.month);
  late int _year = _opening.year;
  late DateRangeMode _mode = _initialMode;

  DateRangeMode get _initialMode {
    final DateTimeRange? range = widget.initial;

    if (range == null) return DateRangeMode.days;
    if (DateSpans.yearOf(range.start, range.end, widget.lastDate) != null) return DateRangeMode.year;
    if (DateSpans.monthOf(range.start, range.end, widget.lastDate) != null) return DateRangeMode.month;

    return DateRangeMode.days;
  }

  DateTime get _opening => widget.initial?.start ?? widget.opensOn ?? widget.lastDate;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime today = widget.lastDate;
    final DateTime? start = _start;
    final bool canGoBack = _month.isAfter(DateTime(widget.firstDate.year, widget.firstDate.month));
    final bool canGoNext = _month.isBefore(DateTime(today.year, today.month));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.rangeTitle, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h4),
        Text(
          start == null ? l10n.rangePickStart : (_end == null ? '${TransactionFilterSheet.dayFormat.format(start)} – ${l10n.rangePickEnd}' : _summary(start, _end!)),
          style: AppTypography.bodyStrong(palette).copyWith(color: start == null ? palette.muted : palette.primary),
        ),
        SizedBox(height: AppSpacing.h12),
        AppSegmented<DateRangeMode>(
          segments: <AppSegment<DateRangeMode>>[
            AppSegment<DateRangeMode>(DateRangeMode.days, l10n.rangeModeDays),
            AppSegment<DateRangeMode>(DateRangeMode.month, l10n.rangeModeMonth),
            AppSegment<DateRangeMode>(DateRangeMode.year, l10n.rangeModeYear),
          ],
          selected: _mode,
          onChanged: (DateRangeMode mode) => setState(() => _mode = mode),
        ),
        if (_mode == DateRangeMode.days) ...<Widget>[
        SizedBox(height: AppSpacing.h12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: AppSpacing.w8,
            children: <Widget>[
            for (final (String, (DateTime, DateTime)) preset in <(String, (DateTime, DateTime))>[
              (l10n.rangeLast7, (today.subtract(const Duration(days: DateRangeSheet.week - 1)), today)),
              (l10n.rangeLast30, (today.subtract(const Duration(days: DateRangeSheet.month - 1)), today)),
              (l10n.rangeThisMonth, (DateTime(today.year, today.month), today)),
              (l10n.rangeLastMonth, (DateTime(today.year, today.month - 1), DateTime(today.year, today.month, 0))),
            ])
              AppChoiceChip(label: preset.$1, selected: _isPreset(preset.$2), onTap: () => _usePreset(preset.$2)),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.h12),
        Row(
          children: <Widget>[
            IconButton(
              tooltip: l10n.rangePreviousMonth,
              onPressed: canGoBack ? () => setState(() => _month = DateTime(_month.year, _month.month - 1)) : null,
              icon: AppIcon(AppIcons.back, color: canGoBack ? palette.ink : palette.faint),
            ),
            Expanded(
              child: Text('${l10n.homeMonth(_month.month)}, ${_month.year}', textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette)),
            ),
            IconButton(
              tooltip: l10n.rangeNextMonth,
              onPressed: canGoNext ? () => setState(() => _month = DateTime(_month.year, _month.month + 1)) : null,
              icon: AppIcon(AppIcons.chevron, color: canGoNext ? palette.ink : palette.faint),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.h4),
        _MonthCalendar(month: _month, start: _start, end: _end, lastDate: today, onTap: _tap),
        ],
        if (_mode == DateRangeMode.month) ...<Widget>[
          SizedBox(height: AppSpacing.h12),
          Row(
            children: <Widget>[
              IconButton(
                tooltip: l10n.homePreviousYear,
                onPressed: _year > widget.firstDate.year ? () => setState(() => _year--) : null,
                icon: AppIcon(AppIcons.back, color: _year > widget.firstDate.year ? palette.ink : palette.faint),
              ),
              Expanded(child: Text('$_year', textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette))),
              IconButton(
                tooltip: l10n.homeNextYear,
                onPressed: _year < today.year ? () => setState(() => _year++) : null,
                icon: AppIcon(AppIcons.chevron, color: _year < today.year ? palette.ink : palette.faint),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.h8),
          _CellGrid(
            children: <Widget>[
              for (int month = 1; month <= DateTime.monthsPerYear; month++)
                MonthCell(
                  label: l10n.homeMonth(month),
                  selected: _isPreset(DateSpans.month(_year, month, today)),
                  enabled: !DateTime(_year, month).isAfter(today),
                  onTap: () => _usePreset(DateSpans.month(_year, month, today)),
                ),
            ],
          ),
        ],
        if (_mode == DateRangeMode.year) ...<Widget>[
          SizedBox(height: AppSpacing.h12),
          _CellGrid(
            children: <Widget>[
              for (int year = today.year; year >= widget.firstDate.year; year--)
                MonthCell(
                  label: '$year',
                  selected: _isPreset(DateSpans.year(year, today)),
                  enabled: true,
                  onTap: () => _usePreset(DateSpans.year(year, today)),
                ),
            ],
          ),
        ],
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            // Cancel is the × in the corner; this slot resets, like the filter sheet.
            AppButton(
              label: l10n.filterReset,
              variant: AppButtonVariant.secondary,
              onPressed: widget.initial == null && start == null
                  ? null
                  : () {
                      widget.onClear();
                      Navigator.of(context).pop();
                    },
            ),
            AppButton(
              label: l10n.rangeApply,
              onPressed: start == null ? null : () => Navigator.of(context).pop(DateTimeRange(start: start, end: _end ?? start)),
            ),
          ],
        ),
      ],
    );
  }

  bool _isPreset((DateTime, DateTime) span) => _start == span.$1 && (_end ?? _start) == span.$2;

  void _usePreset((DateTime, DateTime) span) => setState(() {
        AppMotion.selection();
        _start = span.$1;
        _end = span.$1 == span.$2 ? null : span.$2;
        _month = DateTime(span.$1.year, span.$1.month);
      });

  String _summary(DateTime start, DateTime end) => '${TransactionFilterSheet.dayFormat.format(start)} – ${TransactionFilterSheet.dayFormat.format(end)}';

  /// A tap after a full range starts again; a day before the start moves the start.
  void _tap(DateTime day) {
    AppMotion.selection();
    setState(() {
      final DateTime? start = _start;

      if (start == null || _end != null || day.isBefore(start)) {
        _start = day;
        _end = null;
      } else {
        _end = day == start ? null : day;
      }
    });
  }
}

/// Three cells a row, for months and years.
class _CellGrid extends StatelessWidget {
  const _CellGrid({required this.children});

  static const int columns = 3;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        spacing: AppSpacing.h8,
        children: <Widget>[
          for (int row = 0; row < children.length; row += columns)
            Row(
              spacing: AppSpacing.w8,
              children: <Widget>[
                for (int i = row; i < row + columns; i++) Expanded(child: i < children.length ? children[i] : const SizedBox.shrink()),
              ],
            ),
        ],
      );
}

/// Seven columns from the locale's first weekday; the range is a soft band with filled ends.
class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({required this.month, required this.start, required this.end, required this.lastDate, required this.onTap});

  static const int daysPerWeek = 7;

  final DateTime month;
  final DateTime? start;
  final DateTime? end;
  final DateTime lastDate;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final int firstWeekday = material.firstDayOfWeekIndex;
    final int lead = (month.weekday % daysPerWeek - firstWeekday + daysPerWeek) % daysPerWeek;
    final int days = DateUtils.getDaysInMonth(month.year, month.month);
    final int weeks = ((lead + days) / daysPerWeek).ceil();

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < daysPerWeek; i++)
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    material.narrowWeekdays[(firstWeekday + i) % daysPerWeek],
                    textAlign: TextAlign.center,
                    style: AppTypography.caption(palette),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.h4),
        for (int week = 0; week < weeks; week++)
          Row(
            children: <Widget>[
              for (int i = 0; i < daysPerWeek; i++)
                Expanded(
                  child: switch (week * daysPerWeek + i - lead + 1) {
                    final int day when day >= 1 && day <= days => _DayCell(
                        day: DateTime(month.year, month.month, day),
                        start: start,
                        end: end,
                        enabled: !DateTime(month.year, month.month, day).isAfter(lastDate),
                        today: DateUtils.isSameDay(DateTime(month.year, month.month, day), lastDate),
                        onTap: onTap,
                      ),
                    _ => SizedBox(height: AppSpacing.touchTarget),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.start, required this.end, required this.enabled, required this.today, required this.onTap});

  final DateTime day;
  final DateTime? start;
  final DateTime? end;
  final bool enabled;
  final bool today;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final DateTime? from = start;
    final DateTime? to = end;
    final bool isStart = from != null && DateUtils.isSameDay(day, from);
    final bool isEnd = to != null && DateUtils.isSameDay(day, to);
    final bool endpoint = isStart || isEnd;
    final bool inside = from != null && to != null && day.isAfter(from) && day.isBefore(to);

    // The band runs edge to edge between the ends, and from the circle's centre outward on the ends.
    final bool bandLeft = inside || (isEnd && from != null && !isStart);
    final bool bandRight = inside || (isStart && to != null && !isEnd);
    final Color ink = endpoint ? palette.onPrimary : (enabled ? palette.ink : palette.faint);

    return Semantics(
      button: true,
      enabled: enabled,
      selected: endpoint || inside,
      label: MaterialLocalizations.of(context).formatFullDate(day),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onTap(day) : null,
        child: SizedBox(
          height: AppSpacing.touchTarget,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Positioned.fill(
                top: AppSpacing.h2,
                bottom: AppSpacing.h2,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: ColoredBox(color: bandLeft ? palette.accentSoft : Colors.transparent)),
                    Expanded(child: ColoredBox(color: bandRight ? palette.accentSoft : Colors.transparent)),
                  ],
                ),
              ),
              Container(
                width: AppSpacing.touchTarget - AppSpacing.h4,
                height: AppSpacing.touchTarget - AppSpacing.h4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: endpoint ? palette.primary : Colors.transparent,
                  border: today && !endpoint ? Border.all(color: palette.primary) : null,
                ),
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: (endpoint || today ? AppTypography.bodyStrong(palette) : AppTypography.body(palette)).copyWith(color: ink),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
