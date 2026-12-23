import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formats.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/providers.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_day_header.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inbox_entry.dart';
import '../providers.dart';

/// Every notice the app raised, newest first and grouped by day. An unread one is bold and dotted; a tap marks it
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
              padding: EdgeInsets.fromLTRB(context.android ? AppSpacing.w4 : AppSpacing.w16, AppSpacing.h12, AppSpacing.gutter, AppSpacing.h8),
              child: Row(
                children: <Widget>[
                  AppRoundButton(icon: AppIcons.backFor(context), label: l10n.commonBack, onTap: () => context.pop()),
                  SizedBox(width: AppSpacing.w8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(l10n.notifTitle, style: AppTypography.title(palette)),
                        if (unread > 0) Text(l10n.notifUnreadCount(unread), style: AppTypography.caption(palette)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? AppEmptyState(kind: AppEmptyKind.page, icon: AppIcons.bell, title: l10n.notifEmpty)
                  : ListView.builder(
                      // No side gutter: the day bands and the rows' press ink span the width; both pad themselves.
                      padding: EdgeInsets.fromLTRB(0, AppSpacing.h8, 0, AppSpacing.h24),
                      itemCount: rows.length,
                      itemBuilder: (BuildContext _, int index) {
                        final Object row = rows[index];

                        if (row is! InboxEntry) {
                          return Padding(
                            padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpacing.h12, bottom: AppSpacing.h4),
                            child: AppDayHeader(day: row as DateTime),
                          );
                        }

                        return Column(
                          children: <Widget>[
                            // A short hairline under the text, never under the icon, parts the rows of one day.
                            if (rows[index - 1] is InboxEntry)
                              Padding(
                                padding: EdgeInsets.only(right: AppSpacing.gutter),
                                child: AppDivider(indent: AppSpacing.gutter + _EntryTile.textIndent),
                              ),
                            _EntryTile(entry: row),
                          ],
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

/// One notice: its name or message over what happened and when, the amount closing the second line.
class _EntryTile extends ConsumerWidget {
  const _EntryTile({required this.entry});

  final InboxEntry entry;

  /// Where the row's text starts, past its icon: the divider between rows starts here.
  static double get textIndent => AppSpacing.rowIcon + AppSpacing.w16;

  static const int _maxLines = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? amount = entry.amount;
    final String note = entry.event ?? _topic(l10n);

    return Semantics(
      button: true,
      child: InkWell(
        onTap: () {
          ref.read(inboxRepositoryProvider).markRead(entry.id, DateTime.now());
          NoticeRouter.open(GoRouter.of(context), entry.payload);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h12),
          child: Row(
            children: <Widget>[
              _KindIcon(entry: entry),
              SizedBox(width: textIndent - AppSpacing.rowIcon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            entry.headline,
                            style: entry.isRead ? AppTypography.body(palette) : AppTypography.bodyStrong(palette),
                            maxLines: _maxLines,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!entry.isRead) ...<Widget>[SizedBox(width: AppSpacing.w8), const _UnreadDot()],
                      ],
                    ),
                    SizedBox(height: AppSpacing.h4),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '$note · ${AppDateFormats.time.format(entry.fireAt)}',
                            style: AppTypography.caption(palette).copyWith(fontFeatures: AppTypography.tabular),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (amount != null) ...<Widget>[
                          SizedBox(width: AppSpacing.w8),
                          Text(
                            '${MoneyUtils.signed(amount, isIncome: entry.flow == NoticeFlow.income)}${l10n.currencySuffix}',
                            style: AppTypography.amount(palette).copyWith(
                              color: palette.amountColor(income: entry.flow == NoticeFlow.income, fixedBill: entry.flow == NoticeFlow.fixedBill),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// What a notice that names no transaction is about.
  String _topic(AppLocalizations l10n) => switch (entry.kind) {
        NoticePayload.bill => l10n.fixedBillsTitle,
        NoticePayload.budget => l10n.budgetTitle,
        NoticePayload.savings => l10n.savingsHome,
        _ => l10n.notifTitle,
      };
}

/// The notice's kind as an icon on a faint wash of its own colour, so kinds tell apart at a glance.
class _KindIcon extends StatelessWidget {
  const _KindIcon({required this.entry});

  /// Stronger than a card's wash: the circle is small and sits straight on the page.
  static const double _washOpacity = 0.14;

  final InboxEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool income = entry.flow == NoticeFlow.income;
    final (IconData icon, Color tone) = switch (entry.kind) {
      NoticePayload.bill => (AppIcons.fixedBill, income ? palette.income : palette.fixedBill),
      NoticePayload.budget => (AppIcons.budget, palette.primary),
      NoticePayload.savings => (AppIcons.forCategory('savings'), palette.categoryColor('savings')),
      NoticePayload.pending => (AppIcons.pending, palette.categoryColors[CategoryTones.blue]),
      _ => income ? (AppIcons.down, palette.income) : (AppIcons.up, palette.expense),
    };

    return Container(
      width: AppSpacing.rowIcon,
      height: AppSpacing.rowIcon,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tone.withValues(alpha: _washOpacity)),
      child: Center(child: AppIcon(icon, size: AppIconSize.small, color: tone)),
    );
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).notifUnread,
      child: Container(
        width: AppSpacing.w8,
        height: AppSpacing.w8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: context.palette.primary),
      ),
    );
  }
}
