import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_formats.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../domain/entities/transaction_record.dart';
import '../../domain/transaction_platform.dart';
import 'platform_picker.dart';

/// One transaction (02): its title, its category · time, then its source's mark with the photo mark.
/// The amount ends the row; + and − carry the meaning, not colour alone. A fixed bill wears its repeat mark on the row icon.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.record, this.onTap, this.showDay = true});

  final TransactionRecord record;
  final VoidCallback? onTap;

  /// False under a day header, which already names the day: the row shows the time alone.
  final bool showDay;

  /// Where the row's text starts, past its icon: a divider between rows starts here.
  static double get textIndent => AppSpacing.rowIcon + AppSpacing.w12;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionPlatform? platform = TransactionPlatforms.byId(record.platformId);
    // Today says so before the time; any other day gives its date.
    final String when = !showDay
        ? AppDateFormats.time.format(record.occurredAt)
        : DateUtils.isSameDay(record.occurredAt, DateTime.now())
            ? l10n.transactionTodayAt(AppDateFormats.time.format(record.occurredAt))
            : AppDateFormats.dayTime.format(record.occurredAt);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.h56),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.h8),
          child: Row(
            children: <Widget>[
              // A fixed bill shows its repeat mark: it is neither pending nor verified.
              // Any other expense says whether it is paid (verified) or still waiting for confirmation.
              _RowIcon(
                iconKey: record.categoryIcon,
                tone: record.categoryTone,
                income: record.isIncome,
                badge: record.isFixedBill
                    ? (icon: AppIcons.fixedBill, colour: palette.fixedBill, label: l10n.fixedBillsTitle)
                    : record.isPending
                    ? (icon: AppIcons.pending, colour: palette.muted, label: l10n.pendingTitle)
                    : record.isIncome
                        ? null
                        : (icon: AppIcons.paid, colour: palette.income, label: l10n.statusPaid),
              ),
              SizedBox(width: textIndent - AppSpacing.rowIcon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(record.displayTitle, style: AppTypography.bodyStrong(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                    SizedBox(height: AppSpacing.h2),
                    // The category, a dot, then the time, right under the title.
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(record.categoryName, style: AppTypography.caption(palette), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        ExcludeSemantics(child: Text(' · ', style: AppTypography.caption(palette))),
                        Flexible(
                          child: Text(when, style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.h2),
                    // Where the money came from, the app it was bought on, then the bill photo mark.
                    Row(
                      children: <Widget>[
                        WalletMark(walletId: record.walletId, size: AppSpacing.walletMarkSmall),
                        if (platform != null) ...<Widget>[
                          SizedBox(width: AppSpacing.w4),
                          Semantics(label: platform.name, child: PlatformMark(platform: platform, size: AppSpacing.walletMarkSmall)),
                        ],
                        if (record.hasBill) ...<Widget>[
                          SizedBox(width: AppSpacing.w4),
                          _Mark(icon: AppIcons.receipt, label: l10n.detailBill),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.w8),
              Text(
                MoneyUtils.signed(record.amount, isIncome: record.isIncome),
                style: AppTypography.amount(palette).copyWith(color: palette.amountColor(income: record.isIncome, fixedBill: record.isFixedBill)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small muted mark before the quiet line; screen readers get its [label].
class _Mark extends StatelessWidget {
  const _Mark({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: AppSpacing.w4),
      child: Semantics(label: label, child: AppIcon(icon, size: AppIconSize.small, color: context.palette.muted)),
    );
  }
}

/// The status badge on a row icon: what it shows, in which colour, and what screen readers say.
typedef _Badge = ({IconData icon, Color colour, String label});

/// A 40 round neutral fill; only the icon takes the category's colour, and money in stays green.
/// A corner badge: verified when paid, a clock while waiting, the repeat mark on a fixed bill.
class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.iconKey, required this.tone, required this.income, this.badge});

  final String iconKey;
  final int? tone;
  final bool income;

  /// Null on money in that is not a fixed bill: it has no status to show.
  final _Badge? badge;

  /// How far the badge hangs past the circle's edge.
  static double get badgeOverhang => AppSpacing.w4;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color colour = income ? palette.income : palette.categoryColor(iconKey, tone: tone);

    final _Badge? mark = badge;
    final Widget circle = Container(
      width: AppSpacing.rowIcon,
      height: AppSpacing.rowIcon,
      decoration: BoxDecoration(shape: BoxShape.circle, color: palette.chip),
      child: Center(child: AppIcon(AppIcons.forCategory(iconKey), size: AppIconSize.small, color: colour)),
    );

    if (mark == null) return circle;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        circle,
        Positioned(
          right: -badgeOverhang,
          bottom: -badgeOverhang,
          child: _Corner(icon: mark.icon, colour: mark.colour, label: mark.label),
        ),
      ],
    );
  }
}

/// The corner badge of a row icon; a ring of the page colour cuts it out of the circle under it.
class _Corner extends StatelessWidget {
  const _Corner({required this.icon, required this.colour, required this.label});

  final IconData icon;
  final Color colour;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: context.palette.background),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.h2 / 2),
          child: AppIcon(icon, size: AppIconSize.small, color: colour, semanticLabel: label),
        ),
      );
}
