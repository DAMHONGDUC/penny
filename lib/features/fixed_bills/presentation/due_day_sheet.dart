import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';

/// Days 1–31; a day past a month's end lands on its last day.
class DueDaySheet extends StatelessWidget {
  const DueDaySheet({super.key, required this.selected});

  static const int days = 31;
  static const int columns = 7;

  final int? selected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.fixedBillDueDay, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.h8,
            crossAxisSpacing: AppSpacing.w8,
            children: <Widget>[
              for (int day = 1; day <= days; day++)
                Semantics(
                  button: true,
                  selected: day == selected,
                  label: l10n.fixedBillDueDayValue(day),
                  excludeSemantics: true,
                  child: Material(
                    color: day == selected ? palette.primary : palette.chip,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.pop(day),
                      child: Center(
                        child: Text(
                          '$day',
                          style: AppTypography.bodyStrong(palette).copyWith(color: day == selected ? palette.onPrimary : palette.ink, fontFeatures: AppTypography.tabular),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
