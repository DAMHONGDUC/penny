import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_primitives.dart';

// The one calendar of the app, first drawn for the date filter: the month header, the month grid and its day cells.
// Every sheet that picks a day uses these, so a day looks and answers the same everywhere.

/// The month and year between back and next; a null callback greys its arrow out.
class AppMonthHeader extends StatelessWidget {
  const AppMonthHeader({super.key, required this.month, this.onPrevious, this.onNext});

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Row(
      children: <Widget>[
        IconButton(
          tooltip: l10n.rangePreviousMonth,
          onPressed: onPrevious,
          icon: AppIcon(AppIcons.back, color: onPrevious != null ? palette.ink : palette.faint),
        ),
        Expanded(
          child: Text('${l10n.homeMonth(month.month)}, ${month.year}', textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette)),
        ),
        IconButton(
          tooltip: l10n.rangeNextMonth,
          onPressed: onNext,
          icon: AppIcon(AppIcons.chevron, color: onNext != null ? palette.ink : palette.faint),
        ),
      ],
    );
  }
}

/// Seven columns from the locale's first weekday; a range is a soft band with filled ends, one day a filled circle.
/// Days before [firstDate] or after [lastDate] cannot be picked; [today] gets a ring.
class AppMonthCalendar extends StatelessWidget {
  const AppMonthCalendar({
    super.key,
    required this.month,
    required this.start,
    required this.lastDate,
    required this.onTap,
    this.end,
    this.firstDate,
    this.today,
  });

  static const int daysPerWeek = 7;
  static const int maxWeeks = 6;

  final DateTime month;
  final DateTime? start;
  final DateTime? end;
  final DateTime? firstDate;
  final DateTime lastDate;
  final DateTime? today;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final int firstWeekday = material.firstDayOfWeekIndex;
    final int lead = (month.weekday % daysPerWeek - firstWeekday + daysPerWeek) % daysPerWeek;
    final int days = DateUtils.getDaysInMonth(month.year, month.month);
    // Always six week rows, the most a month needs, so moving between months never changes the height.
    const int weeks = maxWeeks;
    final DateTime? first = firstDate;

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < daysPerWeek; i++)
              Expanded(
                child: ExcludeSemantics(
                  child: Text(material.narrowWeekdays[(firstWeekday + i) % daysPerWeek], textAlign: TextAlign.center, style: AppTypography.caption(palette)),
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
                    final int day when day >= 1 && day <= days => AppDayCell(
                      day: DateTime(month.year, month.month, day),
                      start: start,
                      end: end,
                      enabled:
                          !DateTime(month.year, month.month, day).isAfter(lastDate) &&
                          (first == null || !DateTime(month.year, month.month, day).isBefore(first)),
                      today: today != null && DateUtils.isSameDay(DateTime(month.year, month.month, day), today),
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

/// One day: a filled circle at a picked end, the soft band between two ends, a ring on today.
class AppDayCell extends StatelessWidget {
  const AppDayCell({
    super.key,
    required this.day,
    required this.start,
    required this.enabled,
    required this.onTap,
    this.end,
    this.today = false,
    this.semanticLabel,
  });

  final DateTime day;
  final DateTime? start;
  final DateTime? end;
  final bool enabled;
  final bool today;
  final ValueChanged<DateTime> onTap;

  /// Read instead of the full date, when the cell stands for a day of any month.
  final String? semanticLabel;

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
      label: semanticLabel ?? MaterialLocalizations.of(context).formatFullDate(day),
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
                  child: Text('${day.day}', style: (endpoint || today ? AppTypography.bodyStrong(palette) : AppTypography.body(palette)).copyWith(color: ink)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
