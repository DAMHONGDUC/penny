import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport, ScrollCacheExtent;
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_day_header.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_floating_button.dart';
import '../../../core/widgets/app_refresh.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/transaction_record.dart';
import '../domain/transaction_list_filter.dart';
import '../providers.dart';
import 'widgets/date_filter_chip.dart';
import 'widgets/filter_tag.dart';
import 'widgets/range_label.dart';
import 'widgets/transaction_filter_sheet.dart';
import 'widgets/transaction_tile.dart';

/// Transactions tab (15): the month as a list under one chip row; bills and search open from the title row.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  /// How far past the screen rows are built while a reveal looks for its row, so a lazy list still builds it.
  static const double _revealCache = 100000;

  /// How long a reveal waits for its row to be listed before it gives up.
  static const Duration _revealWait = Duration(seconds: 3);

  final ScrollController _scroll = ScrollController();
  final GlobalKey _pinnedKey = GlobalKey();
  final GlobalKey _titleKey = GlobalKey();
  final GlobalKey _revealKey = GlobalKey();

  /// The row being brought to the top, and whether it has arrived and flashes.
  String? _revealId;
  bool _flash = false;
  Timer? _giveUp;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    // A reveal set before this tab was ever built.
    WidgetsBinding.instance.addPostFrameCallback((Duration _) => _take(ref.read(revealTransactionProvider)));
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    _scroll.dispose();
    _stuck.dispose();
    super.dispose();
  }

  void _take(String? id) {
    if (id == null || !mounted) return;
    ref.read(revealTransactionProvider.notifier).consume();
    setState(() {
      _revealId = id;
      _flash = false;
    });
    _giveUp?.cancel();
    _giveUp = Timer(_revealWait, () {
      if (mounted && !_flash) setState(() => _revealId = null);
    });
    _seek();
  }

  /// After the frame, scrolls the row to just under the pinned header; until it is listed, the next list change tries again.
  void _seek() => WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        final RenderObject? box = _revealKey.currentContext?.findRenderObject();

        if (!mounted || _revealId == null || _flash || box == null || !_scroll.hasClients) return;
        final ScrollPosition position = _scroll.position;
        final double pinned = _pinnedKey.currentContext?.size?.height ?? 0;
        final double target = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset - pinned;
        // Scrolling up brings the floating title back over the top, so the row stops under it too.
        final double title = target < position.pixels ? _titleKey.currentContext?.size?.height ?? 0 : 0;
        final double to = (target - title).clamp(position.minScrollExtent, position.maxScrollExtent);

        _giveUp?.cancel();
        unawaited(_scroll.animateTo(to, duration: AppMotion.of(context, AppMotion.slow), curve: AppMotion.enter).then((void _) {
          if (mounted) setState(() => _flash = true);
        }));
      });

  /// The chip row is pinned with rows scrolling under it: the title above it has scrolled away. Read on scroll, never in build.
  final ValueNotifier<bool> _stuck = ValueNotifier<bool>(false);

  void _onScroll() {
    final double title = _titleKey.currentContext?.size?.height ?? 0;

    _stuck.value = _scroll.offset > title;
  }

  void _revealed() {
    if (!mounted) return;
    setState(() {
      _revealId = null;
      _flash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    ref.listen<String?>(revealTransactionProvider, (String? _, String? id) => _take(id));
    ref.listen<AsyncValue<List<TransactionRecord>>>(listedTransactionsProvider, (AsyncValue<List<TransactionRecord>>? _, AsyncValue<List<TransactionRecord>> _) => _seek());

    // A plus floating at the bottom right opens manual entry, the same screen as Home's "Manual".
    return Stack(
      children: <Widget>[
        SafeArea(
          bottom: false,
          child: AppRefresh(
            screen: 'transactions',
            providers: <ProviderOrFamily>[listedTransactionsProvider, walletsProvider],
            child: CustomScrollView(
              controller: _scroll,
              scrollCacheExtent: _revealId != null && !_flash ? const ScrollCacheExtent.pixels(_revealCache) : null,
              physics: AppRefresh.physics,
              slivers: <Widget>[
                // The title row scrolls away with the list and floats back on a small scroll up, above the pinned chips.
                SliverFloatingHeader(
                  child: ColoredBox(
                    key: _titleKey,
                    color: palette.background,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, 0),
                      child: Row(
                        children: <Widget>[
                          Expanded(child: Text(l10n.navTransactions, style: AppTypography.title(palette))),
                          // The bill photos open on a screen of their own.
                          AppRoundButton(icon: AppIcons.receipt, label: l10n.txBills, onTap: () => context.push(AppRoutes.bills)),
                          AppRoundButton(icon: AppIcons.search, label: l10n.searchTitle, onTap: () => context.push(AppRoutes.search)),
                        ],
                      ),
                    ),
                  ),
                ),
                // The one chip row stays on top while the month scrolls under it, with a hairline once something is under it.
                PinnedHeaderSliver(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _stuck,
                    builder: (BuildContext _, bool stuck, Widget? row) => DecoratedBox(
                      key: _pinnedKey,
                      decoration: BoxDecoration(
                        color: palette.background,
                        border: Border(bottom: BorderSide(color: stuck ? palette.line : palette.background, width: AppSpacing.hairline)),
                      ),
                      child: row,
                    ),
                    child: Padding(padding: EdgeInsets.only(top: AppSpacing.h8, bottom: AppSpacing.h4), child: const _FilterRow()),
                  ),
                ),
                // No month title: the Date chip names the month or the range on show.
                // The list keeps no side gutter here: its day titles and rows carry the gutter inside, so their ink spans the width.
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(0, AppSpacing.h4, 0, AppFloatingButton.clearance(context)),
                  sliver: _MonthList(revealId: _revealId, revealKey: _revealKey, flash: _flash, onRevealed: _revealed),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: AppSpacing.navInset,
          bottom: AppFloatingButton.bottom(context),
          child: AppFloatingButton(icon: AppIcons.add, label: l10n.homeQuickManual, onTap: () => context.push(AppRoutes.add)),
        ),
      ],
    );
  }
}

class _MonthList extends ConsumerWidget {
  const _MonthList({required this.revealId, required this.revealKey, required this.flash, required this.onRevealed});

  /// The row a reveal brings to the top; it carries [revealKey] and flashes once [flash] turns on.
  final String? revealId;
  final GlobalKey revealKey;
  final bool flash;
  final VoidCallback onRevealed;

  /// The gap above and below a day's title.
  static double get _headerGap => AppSpacing.h8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<TransactionRecord>> records = ref.watch(listedTransactionsProvider);
    final TransactionListFilter filter = ref.watch(transactionListFilterProvider);
    final List<TransactionRecord> all = records.value ?? const <TransactionRecord>[];
    final List<TransactionRecord> items = filter.apply(all);

    final EdgeInsets gutter = EdgeInsets.symmetric(horizontal: AppSpacing.gutter);

    // Either empty sits in the middle of the area the list would fill.
    if (records.hasValue && all.isNotEmpty && items.isEmpty) return const _NoMatch();
    if (records.hasValue && items.isEmpty) {
      return AppEmptyFill(empty: AppEmptyState(title: l10n.homeEmptyTitle, body: l10n.homeEmptyBody));
    }

    // Sorted by date, each day is a section under its own title and total; sorted by amount, days interleave, so the rows stay one section.
    final bool byDay = filter.sort == TxSort.newest || filter.sort == TxSort.oldest;
    final List<_DaySection> sections = byDay ? _DaySection.group(items) : <_DaySection>[_DaySection(null, items)];

    return SliverList.builder(
      itemCount: sections.length,
      itemBuilder: (BuildContext context, int index) {
        final _DaySection section = sections[index];

        // The same gap above and below a day's title, so neither row's press and hover ink touches it.
        return Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : _headerGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (section.day case final DateTime day) ...<Widget>[
                AppDayHeader(day: day, trailing: _DayTotal(net: section.net)),
                SizedBox(height: _headerGap),
              ],
              for (int i = 0; i < section.records.length; i++) ...<Widget>[
                // A short hairline under the text, never under the icon, parts rows of one day.
                if (i > 0) Padding(padding: EdgeInsets.only(right: AppSpacing.gutter), child: AppDivider(indent: AppSpacing.gutter + TransactionTile.textIndent)),
                _row(context, ref, palette, gutter, section.records[i]),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, AppPalette palette, EdgeInsets gutter, TransactionRecord record) {
    final Widget row = _dismissible(context, ref, palette, gutter, record);

    if (record.id != revealId) return row;

    return KeyedSubtree(key: revealKey, child: _RevealFlash(play: flash, onDone: onRevealed, child: row));
  }

  Widget _dismissible(BuildContext context, WidgetRef ref, AppPalette palette, EdgeInsets gutter, TransactionRecord record) => Dismissible(
        key: ValueKey<String>(record.id),
        direction: DismissDirection.endToStart,
        background: ColoredBox(
          color: palette.danger,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(padding: EdgeInsets.only(right: AppSpacing.w20), child: AppIcon(AppIcons.delete, color: palette.onPrimary)),
          ),
        ),
        // The row goes only once the delete landed; on failure it stays where it was.
        confirmDismiss: (DismissDirection _) => _delete(context, ref, record),
        // The gutter sits inside the tile, so its press and hover ink span the width.
        child: TransactionTile(
          record: record,
          padding: gutter,
          onTap: () => context.push('${AppRoutes.transaction}?${AppRoutes.idParam}=${record.id}'),
        ),
      );

  Future<bool> _delete(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(transactionActionsProvider).delete(record);
      if (context.mounted) AppNotice(message: l10n.homeDeleted).show(context);

      return true;
    } catch (error) {
      // The repository logged it with its stack.
      AppLogger.warning(LogFlow.transactions, 'delete not done', <String, Object?>{'id': record.id, 'error': error.toString()});
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);

      return false;
    }
  }
}

/// One day's records under its title, or with no [day] the rows of an amount sort, which keep no title.
class _DaySection {
  const _DaySection(this.day, this.records);

  final DateTime? day;
  final List<TransactionRecord> records;

  /// Money in less money out over the day's records.
  int get net => records.fold<int>(0, (int sum, TransactionRecord r) => r.isIncome ? sum + r.amount : sum - r.amount);

  /// A section per run of records that share a day; the records come already sorted by date.
  static List<_DaySection> group(List<TransactionRecord> records) {
    final List<_DaySection> sections = <_DaySection>[];

    for (final TransactionRecord record in records) {
      final DateTime at = record.occurredAt;

      if (sections.isEmpty || !DateUtils.isSameDay(sections.last.day, at)) {
        sections.add(_DaySection(DateUtils.dateOnly(at), <TransactionRecord>[]));
      }
      sections.last.records.add(record);
    }

    return sections;
  }
}

/// The day's net at the end of its title, signed and coloured like a row's amount; plain text, like the title.
class _DayTotal extends StatelessWidget {
  const _DayTotal({required this.net});

  final int net;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool income = net >= 0;

    return Text(
      MoneyUtils.signed(net.abs(), isIncome: income),
      maxLines: 1,
      style: AppTypography.captionStrong(palette).copyWith(color: palette.amountColor(income: income)),
    );
  }
}

/// A soft accent tint that rises, holds and fades behind a just-saved row, then calls [onDone].
class _RevealFlash extends StatefulWidget {
  const _RevealFlash({required this.play, required this.onDone, required this.child});

  final bool play;
  final VoidCallback onDone;
  final Widget child;

  @override
  State<_RevealFlash> createState() => _RevealFlashState();
}

class _RevealFlashState extends State<_RevealFlash> with SingleTickerProviderStateMixin {
  static const Duration _length = Duration(milliseconds: 1600);

  late final AnimationController _controller = AnimationController(vsync: this, duration: _length);
  late final Animation<double> _tint = TweenSequence<double>(<TweenSequenceItem<double>>[
    TweenSequenceItem<double>(tween: Tween<double>(begin: 0, end: 1).chain(CurveTween(curve: AppMotion.enter)), weight: 15),
    TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 45),
    TweenSequenceItem<double>(tween: Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: AppMotion.exit)), weight: 40),
  ]).animate(_controller);

  @override
  void initState() {
    super.initState();
    if (widget.play) _start();
  }

  @override
  void didUpdateWidget(_RevealFlash old) {
    super.didUpdateWidget(old);
    if (widget.play && !old.play) _start();
  }

  void _start() => unawaited(_controller.forward(from: 0).then((void _) => widget.onDone()));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color tint = context.palette.accentSoft;

    return AnimatedBuilder(
      animation: _tint,
      builder: (BuildContext _, Widget? child) => ColoredBox(color: tint.withValues(alpha: tint.a * _tint.value), child: child),
      child: widget.child,
    );
  }
}

/// The whole filter sheet, or with [only] the small sheet behind one chip.
Future<void> _openFilter(BuildContext context, {TxFilterGroup? only}) => AppSheet(child: TransactionFilterSheet(only: only)).show<void>(context);

/// Round filter button with how many groups are on.
class _FilterButton extends ConsumerWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = ref.watch(transactionListFilterProvider).activeCount;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Semantics(
          button: true,
          label: count == 0 ? l10n.filterButton : l10n.filterButtonActive(count),
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openFilter(context),
            child: SizedBox(
              width: AppSpacing.touchTarget,
              height: AppSpacing.touchTarget,
              child: Center(
                child: Container(
                  width: AppSpacing.chipHeight,
                  height: AppSpacing.chipHeight,
                  decoration: BoxDecoration(color: palette.chip, shape: BoxShape.circle),
                  child: Center(child: AppIcon(AppIcons.filter, size: AppIconSize.small, color: palette.ink)),
                ),
              ),
            ),
          ),
        ),
        if (count > 0)
          Positioned(
            top: AppSpacing.h2,
            right: 0,
            child: ExcludeSemantics(
              child: Container(
                constraints: BoxConstraints(minWidth: AppSpacing.h16, minHeight: AppSpacing.h16),
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
                decoration: BoxDecoration(color: palette.primary, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
                child: Center(child: Text('$count', style: AppTypography.captionStrong(palette).copyWith(color: palette.onPrimary))),
              ),
            ),
          ),
      ],
    );
  }
}

/// The filter button, then one chip per group in the order people reach for them; each chip opens that group alone.
/// An active chip is tinted and shows its value; its sheet's Reset clears it. An idle one shows the group name.
class _FilterRow extends ConsumerWidget {
  const _FilterRow();


  static const List<TxFilterGroup> order = <TxFilterGroup>[
    TxFilterGroup.days,
    TxFilterGroup.status,
    TxFilterGroup.amount,
    TxFilterGroup.kind,
    TxFilterGroup.categories,
    TxFilterGroup.wallets,
    TxFilterGroup.bill,
    TxFilterGroup.sort,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionListFilter filter = ref.watch(transactionListFilterProvider);
    final List<TransactionRecord> records = ref.watch(listedTransactionsProvider).value ?? const <TransactionRecord>[];
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Map<String, String> categories = <String, String>{for (final TransactionRecord r in records) r.categoryId: r.categoryName};
    final TransactionListFilterController controller = ref.read(transactionListFilterProvider.notifier);
    final List<TxFilterGroup> active = filter.activeGroups;

    // A plain row, not a lazy list: about ten chips, and each must exist for screen readers.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          const _FilterButton(),
          SizedBox(width: AppSpacing.w8),
          if (active.length > 1) ...<Widget>[
            FilterTag(label: l10n.filterClear, onTap: controller.clear, opens: false),
            SizedBox(width: AppSpacing.w8),
          ],
          for (final TxFilterGroup group in order) ...<Widget>[
            if (group == TxFilterGroup.days)
              DateFilterChip(
                range: filter.from == null ? null : (filter.from!, filter.to ?? filter.from!),
                monthKey: ref.watch(selectedMonthProvider),
                onChanged: ((DateTime, DateTime)? range) => range == null
                    ? controller.remove(TxFilterGroup.days)
                    : controller.set(ref.read(transactionListFilterProvider).withDays(range.$1, range.$2)),
              )
            else
              FilterTag(
                label: active.contains(group) ? _label(l10n, filter, group, categories, wallets) : _groupName(l10n, group),
                onTap: () => _openFilter(context, only: group),
                active: active.contains(group),
              ),
            SizedBox(width: AppSpacing.w8),
          ],
        ],
      ),
    );
  }

  static String _groupName(AppLocalizations l10n, TxFilterGroup group) => switch (group) {
        TxFilterGroup.sort => l10n.filterSort,
        TxFilterGroup.kind => l10n.filterKind,
        TxFilterGroup.status => l10n.filterStatus,
        TxFilterGroup.bill => l10n.filterPhoto,
        TxFilterGroup.amount => l10n.filterAmount,
        TxFilterGroup.days => l10n.filterDays,
        TxFilterGroup.categories => l10n.filterCategories,
        TxFilterGroup.wallets => l10n.filterWallets,
      };

  static String _label(AppLocalizations l10n, TransactionListFilter f, TxFilterGroup group, Map<String, String> categories, List<Wallet> wallets) {
    String several(Set<String> ids, String Function(String id) name) =>
        ids.length == 1 ? name(ids.first) : l10n.filterCountMore(name(ids.first), ids.length - 1);
    String money(int amount) => '${MoneyUtils.format(amount)} ${l10n.currencySuffix}';

    return switch (group) {
      TxFilterGroup.sort => switch (f.sort) {
          TxSort.newest => l10n.sortNewest,
          TxSort.oldest => l10n.sortOldest,
          TxSort.largest => l10n.sortLargest,
          TxSort.smallest => l10n.sortSmallest,
        },
      TxFilterGroup.kind => f.kind == TxKindFilter.income ? l10n.addIncome : l10n.addExpense,
      TxFilterGroup.status => f.status == TxStatusFilter.pending ? l10n.statusPending : l10n.statusPaid,
      TxFilterGroup.bill => f.bill == TxBillFilter.withPhoto ? l10n.filterWithPhoto : l10n.filterWithoutPhoto,
      TxFilterGroup.categories => several(f.categoryIds, (String id) => categories[id] ?? id),
      TxFilterGroup.wallets => several(f.walletIds, (String id) => wallets.where((Wallet w) => w.id == id).firstOrNull?.name ?? id),
      TxFilterGroup.amount => f.minAmount != null && f.maxAmount != null
          ? '${MoneyUtils.format(f.minAmount!)} – ${money(f.maxAmount!)}'
          : (f.minAmount != null ? l10n.filterAmountFrom(money(f.minAmount!)) : l10n.filterAmountTo(money(f.maxAmount!))),
      TxFilterGroup.days => RangeLabel.of(l10n, f.from ?? f.to!, f.to ?? f.from!),
    };
  }
}

/// The month has rows, but none pass the filter.
class _NoMatch extends ConsumerWidget {
  const _NoMatch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AppEmptyState(
      icon: AppIcons.filter,
      title: l10n.filterNoMatch,
      actionLabel: l10n.filterClear,
      onAction: ref.read(transactionListFilterProvider.notifier).clear,
    );
  }
}
