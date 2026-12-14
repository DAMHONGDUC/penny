import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formats.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_day_header.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inbox_entry.dart';
import '../providers.dart';

/// Every notice the app raised, newest first and grouped by day. An unread one is tinted and dotted; a tap marks it
/// read and opens what it is about.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<InboxEntry> entries = ref.watch(inboxEntriesProvider).value ?? const <InboxEntry>[];
    final int unread = ref.watch(inboxUnreadProvider).value ?? 0;
    final List<Object> rows = _rows(entries);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.w16, AppSpacing.h12, AppSpacing.gutter, AppSpacing.h8),
              child: Row(
                children: <Widget>[
                  AppRoundButton(icon: AppIcons.back, label: l10n.commonBack, onTap: () => context.pop()),
                  SizedBox(width: AppSpacing.w8),
                  Expanded(child: Text(l10n.notifTitle, style: AppTypography.title(palette))),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? AppEmptyState(kind: AppEmptyKind.page, icon: AppIcons.bell, title: l10n.notifEmpty)
                  : ListView.builder(
                      // No side gutter: the day bands span the width; the entries pad themselves.
                      padding: EdgeInsets.fromLTRB(0, AppSpacing.h8, 0, AppSpacing.h24),
                      itemCount: rows.length,
                      itemBuilder: (BuildContext _, int index) {
                        final Object row = rows[index];

                        return row is InboxEntry
                            ? Padding(
                                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.listItemGap),
                                child: _EntryTile(entry: row),
                              )
                            : Padding(
                                padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpacing.h12, bottom: AppSpacing.h8),
                                child: AppDayHeader(day: row as DateTime),
                              );
                      },
                    ),
            ),
            if (unread > 0)
              AppBottomActions(
                actions: <Widget>[
                  AppButton(
                    label: l10n.notifMarkAll,
                    variant: AppButtonVariant.secondary,
                    icon: AppIcons.check,
                    onPressed: () => ref.read(inboxRepositoryProvider).markAllRead(DateTime.now()),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// A day (a [DateTime]) before each run of entries, which arrive newest first.
  List<Object> _rows(List<InboxEntry> entries) {
    final List<Object> rows = <Object>[];
    DateTime? day;

    for (final InboxEntry entry in entries) {
      final DateTime at = entry.fireAt;

      if (day == null || !DateUtils.isSameDay(day, at)) {
        day = at;
        rows.add(DateTime(at.year, at.month, at.day));
      }
      rows.add(entry);
    }

    return rows;
  }
}

class _EntryTile extends ConsumerWidget {
  const _EntryTile({required this.entry});

  final InboxEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final TextStyle text = entry.isRead ? AppTypography.body(palette) : AppTypography.bodyStrong(palette);
    final int? amount = entry.amount;

    return AppCard(
      radius: AppSpacing.r20,
      color: entry.isRead ? palette.surface : palette.accentSoft,
      onTap: () {
        ref.read(inboxRepositoryProvider).markRead(entry.id, DateTime.now());
        NoticeRouter.open(GoRouter.of(context), entry.payload);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
        child: Row(
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: AppSpacing.rowIcon,
                  height: AppSpacing.rowIcon,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: palette.chip),
                  child: Center(child: AppIcon(_icon(entry.kind), size: AppIconSize.small)),
                ),
                if (!entry.isRead)
                  Positioned(
                    right: -AppSpacing.w2,
                    top: -AppSpacing.h2,
                    child: Container(
                      width: AppSpacing.w8 + AppSpacing.w2,
                      height: AppSpacing.w8 + AppSpacing.w2,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: palette.danger, border: Border.all(color: palette.accentSoft, width: AppSpacing.h2 / 2)),
                    ),
                  ),
              ],
            ),
            SizedBox(width: AppSpacing.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(entry.body, style: text),
                  SizedBox(height: AppSpacing.h2),
                  Text(AppDateFormats.time.format(entry.fireAt), style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular)),
                ],
              ),
            ),
            if (amount != null) ...<Widget>[
              SizedBox(width: AppSpacing.w8),
              Text(
                '${MoneyUtils.signed(amount, isIncome: entry.flow == NoticeFlow.income)}${AppLocalizations.of(context).currencySuffix}',
                style: AppTypography.amount(palette).copyWith(color: _amountColor(palette, entry.flow)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _icon(String kind) => switch (kind) {
        NoticePayload.bill => AppIcons.fixedBill,
        NoticePayload.budget => AppIcons.budget,
        NoticePayload.savings => AppIcons.cash,
        NoticePayload.pending => AppIcons.pending,
        _ => AppIcons.receipt,
      };

  static Color _amountColor(AppPalette palette, NoticeFlow flow) => palette.amountColor(income: flow == NoticeFlow.income, fixedBill: flow == NoticeFlow.fixedBill);
}
