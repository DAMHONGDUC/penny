import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../providers.dart';

/// "Tháng 12 ⌄": opens the month-and-year picker; one look for Home and Statistics.
class MonthHeader extends ConsumerWidget {
  const MonthHeader({super.key, this.compact = false});

  /// Body-size label, for the end of a title row (Statistics).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final DateTime start = MonthUtils.startOf(monthKey);
    final String month = l10n.homeMonth(start.month);
    // The year shows only when it is not this year, so the usual title stays short.
    final String label = start.year == DateTime.now().year ? month : '$month · ${start.year}';

    return Semantics(
      button: true,
      label: '$label, ${l10n.homePickMonth}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.r12),
        onTap: () => _pick(context, ref, monthKey),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Shrinks with an ellipsis when a button shares the row and the text is large.
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: compact ? AppTypography.bodyStrong(palette) : AppTypography.title(palette),
                ),
              ),
              SizedBox(width: AppSpacing.w4),
              AppIcon(AppIcons.expand, size: AppIconSize.small, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref, String current) async {
    final String? picked = await AppSheet(child: MonthYearPicker(selected: current)).show<String>(context);

    if (picked == null) return;
    unawaited(AppMotion.selection());
    ref.read(selectedMonthProvider.notifier).select(picked);
  }
}

/// A year row with arrows over a 3 × 4 grid of months; pops the picked month key. Months after this one are off.
class MonthYearPicker extends StatefulWidget {
  const MonthYearPicker({super.key, required this.selected});

  /// Columns of the month grid.
  static const int columns = 3;

  final String selected;

  @override
  State<MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<MonthYearPicker> {
  late int _year = MonthUtils.startOf(widget.selected).year;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = DateTime.now();
    final List<int> months = List<int>.generate(DateTime.monthsPerYear, (int index) => index + 1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.homePickMonth, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h12),
        Row(
          children: <Widget>[
            IconButton(
              tooltip: l10n.homePreviousYear,
              onPressed: () => setState(() => _year--),
              icon: AppIcon(AppIcons.back, color: palette.ink),
            ),
            Expanded(child: Text('$_year', textAlign: TextAlign.center, style: AppTypography.bodyStrong(palette))),
            IconButton(
              tooltip: l10n.homeNextYear,
              onPressed: _year < now.year ? () => setState(() => _year++) : null,
              icon: AppIcon(AppIcons.chevron, color: _year < now.year ? palette.ink : palette.faint),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.h8),
        for (int row = 0; row < months.length; row += MonthYearPicker.columns) ...<Widget>[
          if (row > 0) SizedBox(height: AppSpacing.h8),
          Row(
            children: <Widget>[
              for (final int month in months.sublist(row, row + MonthYearPicker.columns)) ...<Widget>[
                if (month % MonthYearPicker.columns != 1) SizedBox(width: AppSpacing.w8),
                Expanded(
                  child: MonthCell(
                    label: l10n.homeMonth(month),
                    selected: MonthUtils.keyOf(DateTime(_year, month)) == widget.selected,
                    enabled: DateTime(_year, month).isBefore(DateTime(now.year, now.month + 1)),
                    onTap: () => Navigator.of(context).pop(MonthUtils.keyOf(DateTime(_year, month))),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// One month or year in a picker grid: a filled chip, primary when picked, faint when out of reach.
class MonthCell extends StatelessWidget {
  const MonthCell({super.key, required this.label, required this.selected, required this.enabled, required this.onTap});

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color ink = selected ? palette.onPrimary : (enabled ? palette.ink : palette.faint);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? palette.primary : palette.chip,
        borderRadius: BorderRadius.circular(AppSpacing.r12),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.r12),
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
            child: Center(
              child: Text(label, style: (selected ? AppTypography.bodyStrong(palette) : AppTypography.body(palette)).copyWith(color: ink)),
            ),
          ),
        ),
      ),
    );
  }
}
