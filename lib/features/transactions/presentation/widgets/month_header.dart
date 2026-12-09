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

/// "Tháng 12 ⌄": opens a sheet of recent months; shared by Home and Statistics.
class MonthHeader extends ConsumerWidget {
  const MonthHeader({super.key, this.compact = false});

  /// How many months the sheet offers, newest first.
  static const int monthsShown = 12;

  /// Body-size label, for the end of a title row (Statistics).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final String label = l10n.homeMonth(MonthUtils.startOf(monthKey).month);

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
              Text(label, style: compact ? AppTypography.bodyStrong(palette) : AppTypography.title(palette)),
              SizedBox(width: AppSpacing.w4),
              AppIcon(AppIcons.expand, size: AppIconSize.small, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref, String current) async {
    final List<String> months = <String>[MonthUtils.currentKey()];

    while (months.length < monthsShown) {
      months.add(MonthUtils.previous(months.last));
    }
    final String? picked = await AppSheet(child: _MonthList(months: months, selected: current)).show<String>(context);

    if (picked == null) return;
    unawaited(AppMotion.selection());
    ref.read(selectedMonthProvider.notifier).select(picked);
  }
}

class _MonthList extends StatelessWidget {
  const _MonthList({required this.months, required this.selected});

  final List<String> months;
  final String selected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.homePickMonth, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h12),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              for (final String key in months)
                InkWell(
                  onTap: () => Navigator.of(context).pop(key),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: AppSpacing.rowHeight),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${l10n.homeMonth(MonthUtils.startOf(key).month)} · ${MonthUtils.startOf(key).year}',
                            style: key == selected ? AppTypography.bodyStrong(palette) : AppTypography.body(palette),
                          ),
                        ),
                        if (key == selected) AppIcon(AppIcons.check, color: palette.primary),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
