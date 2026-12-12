import '../../categories/domain/enums/category_enums.dart';
import 'entities/transaction_record.dart';

enum TxSort { newest, oldest, largest, smallest }

/// Three-way choice where `any` means no narrowing.
enum TxKindFilter { any, expense, income }

enum TxStatusFilter { any, paid, pending }

enum TxBillFilter { any, withPhoto, withoutPhoto }

/// One thing the filter narrows by; each active group is one chip under the tab switch.
enum TxFilterGroup { sort, kind, status, bill, categories, wallets, amount, days }

/// What the Transactions tab narrows the month by, and its order. Empty sets and nulls match everything.
final class TransactionListFilter {
  const TransactionListFilter({
    this.sort = TxSort.newest,
    this.kind = TxKindFilter.any,
    this.status = TxStatusFilter.any,
    this.bill = TxBillFilter.any,
    this.categoryIds = const <String>{},
    this.walletIds = const <String>{},
    this.minAmount,
    this.maxAmount,
    this.from,
    this.to,
  });

  final TxSort sort;
  final TxKindFilter kind;
  final TxStatusFilter status;
  final TxBillFilter bill;
  final Set<String> categoryIds;
  final Set<String> walletIds;

  /// Whole đồng, both ends included.
  final int? minAmount;
  final int? maxAmount;

  /// Days, both included; only the date part counts.
  final DateTime? from;
  final DateTime? to;

  /// The groups that narrow or reorder the list, in chip order; a non-default order counts too.
  List<TxFilterGroup> get activeGroups => <TxFilterGroup>[
        if (sort != TxSort.newest) TxFilterGroup.sort,
        if (kind != TxKindFilter.any) TxFilterGroup.kind,
        if (status != TxStatusFilter.any) TxFilterGroup.status,
        if (bill != TxBillFilter.any) TxFilterGroup.bill,
        if (categoryIds.isNotEmpty) TxFilterGroup.categories,
        if (walletIds.isNotEmpty) TxFilterGroup.wallets,
        if (minAmount != null || maxAmount != null) TxFilterGroup.amount,
        if (from != null || to != null) TxFilterGroup.days,
      ];

  int get activeCount => activeGroups.length;

  bool get isEmpty => activeCount == 0;

  bool matches(TransactionRecord record) {
    final int? low = minAmount;
    final int? high = maxAmount;
    final DateTime day = DateTime(record.occurredAt.year, record.occurredAt.month, record.occurredAt.day);
    final DateTime? start = from;
    final DateTime? end = to;

    if (kind == TxKindFilter.expense && record.kind != CategoryKind.expense) return false;
    if (kind == TxKindFilter.income && record.kind != CategoryKind.income) return false;
    if (status == TxStatusFilter.paid && record.isPending) return false;
    if (status == TxStatusFilter.pending && !record.isPending) return false;
    if (bill == TxBillFilter.withPhoto && !record.hasBill) return false;
    if (bill == TxBillFilter.withoutPhoto && record.hasBill) return false;
    if (categoryIds.isNotEmpty && !categoryIds.contains(record.categoryId)) return false;
    if (walletIds.isNotEmpty && !walletIds.contains(record.walletId)) return false;
    if (low != null && record.amount < low) return false;
    if (high != null && record.amount > high) return false;
    if (start != null && day.isBefore(DateTime(start.year, start.month, start.day))) return false;

    return end == null || !day.isAfter(DateTime(end.year, end.month, end.day));
  }

  List<TransactionRecord> apply(List<TransactionRecord> records) {
    final List<TransactionRecord> kept = records.where(matches).toList();

    kept.sort(
      (TransactionRecord a, TransactionRecord b) => switch (sort) {
        TxSort.newest => b.occurredAt.compareTo(a.occurredAt),
        TxSort.oldest => a.occurredAt.compareTo(b.occurredAt),
        TxSort.largest => b.amount.compareTo(a.amount),
        TxSort.smallest => a.amount.compareTo(b.amount),
      },
    );

    return kept;
  }

  /// The same filter with [group] back to matching everything.
  TransactionListFilter without(TxFilterGroup group) => TransactionListFilter(
        sort: group == TxFilterGroup.sort ? TxSort.newest : sort,
        kind: group == TxFilterGroup.kind ? TxKindFilter.any : kind,
        status: group == TxFilterGroup.status ? TxStatusFilter.any : status,
        bill: group == TxFilterGroup.bill ? TxBillFilter.any : bill,
        categoryIds: group == TxFilterGroup.categories ? const <String>{} : categoryIds,
        walletIds: group == TxFilterGroup.wallets ? const <String>{} : walletIds,
        minAmount: group == TxFilterGroup.amount ? null : minAmount,
        maxAmount: group == TxFilterGroup.amount ? null : maxAmount,
        from: group == TxFilterGroup.days ? null : from,
        to: group == TxFilterGroup.days ? null : to,
      );

  /// The same filter over the days [start] to [end], both included.
  TransactionListFilter withDays(DateTime start, DateTime end) => TransactionListFilter(
        sort: sort,
        kind: kind,
        status: status,
        bill: bill,
        categoryIds: categoryIds,
        walletIds: walletIds,
        minAmount: minAmount,
        maxAmount: maxAmount,
        from: start,
        to: end,
      );

  /// Without the day range, for when another month is picked.
  TransactionListFilter withoutDays() => without(TxFilterGroup.days);
}
