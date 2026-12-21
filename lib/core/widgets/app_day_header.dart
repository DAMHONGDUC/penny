import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_formats.dart';

/// The title over one day's rows, Today or the date, on a band that spans the whole screen width.
/// Place it outside the page gutter: the band carries the gutter inside, lining up with the rows. [trailing] sits at the far end, e.g. the day's total.
class AppDayHeader extends StatelessWidget {
  const AppDayHeader({super.key, required this.day, this.trailing});

  final DateTime day;
  final Widget? trailing;

  /// How [day] reads as a section title.
  static String label(AppLocalizations l10n, DateTime day) =>
      DateUtils.isSameDay(day, DateTime.now()) ? l10n.addToday : AppDateFormats.day.format(day);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      header: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: palette.chip, borderRadius: BorderRadius.circular(AppSpacing.r12)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(child: Text(label(AppLocalizations.of(context), day), style: AppTypography.captionStrong(palette).copyWith(color: palette.muted))),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
