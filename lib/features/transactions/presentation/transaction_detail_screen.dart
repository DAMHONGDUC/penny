import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../payment_methods/presentation/wallet_mark.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/utils/month_utils.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/presentation/bill_image.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../categories/providers.dart';
import '../../qr/presentation/pending_section.dart';
import '../domain/entities/transaction_record.dart';
import '../../bills/providers.dart';
import '../providers.dart';
import 'widgets/transaction_edit_sheets.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// One transaction: every field editable in its own sheet, the pending answer, the bill photo, delete.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionRecord? record = ref.watch(transactionProvider(id)).value;
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final DateFormat when = DateFormat('EEEE, dd/MM/yyyy · HH:mm', Localizations.localeOf(context).languageCode);
    final DateFormat short = DateFormat('dd/MM/yyyy · HH:mm');

    // Watched here so the budget check after an edit has them ready; reading the future at save time never resolves.
    if (record != null) ref.watch(monthCategoriesProvider((MonthUtils.keyOf(record.occurredAt), CategoryKind.expense)));

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.detailTitle),
      bottomNavigationBar: record == null
          ? null
          : AppBottomActions(
              above: record.isPending
                  ? <Widget>[
                      AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.secondary, onPressed: () => _reject(context, ref, record)),
                      AppButton(label: l10n.pendingPaid, onPressed: () => _confirm(context, ref, record)),
                    ]
                  : const <Widget>[],
              actions: record.billPhotoPath != null
                  ? <Widget>[
                      AppButton(label: l10n.detailRemovePhoto, variant: AppButtonVariant.danger, onPressed: () => _removePhoto(context, ref, record)),
                      AppButton(label: l10n.detailReplace, variant: AppButtonVariant.secondary, onPressed: () => _addPhoto(context, ref, record)),
                    ]
                  : <Widget>[
                      AppButton(label: l10n.detailAddPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.camera, onPressed: () => _addPhoto(context, ref, record)),
                    ],
            ),
      body: record == null
          ? const SizedBox.shrink()
          : SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h32),
                children: <Widget>[
                  Text(record.note.isEmpty ? record.categoryName : record.note, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.title(palette)),
                  SizedBox(height: AppSpacing.h4),
                  AmountText(amount: record.amount, sign: record.isIncome ? '+' : '−', style: AppTypography.display(palette).copyWith(color: palette.amountColor(income: record.isIncome, fixedBill: record.isFixedBill))),
                  SizedBox(height: AppSpacing.h4),
                  Text(record.isFixedBill ? '${when.format(record.occurredAt)} · ${l10n.fixedBillsTitle}' : when.format(record.occurredAt), style: AppTypography.caption(palette)),
                  SizedBox(height: AppSpacing.h16),
                  if (record.billPhotoPath != null) ...<Widget>[
                    AppSectionHeader(l10n.detailBill),
                    SizedBox(height: AppSpacing.h8),
                    // A thumbnail only: the full photo opens on tap.
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        button: true,
                        label: '${l10n.detailBill} · ${l10n.detailZoom}',
                        excludeSemantics: true,
                        child: GestureDetector(
                          onTap: () => BillViewer.show(context, record.billPhotoPath!),
                          child: Container(
                            width: AppSpacing.billThumb,
                            height: AppSpacing.billThumb,
                            foregroundDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppSpacing.r16),
                              border: Border.all(color: palette.line, width: AppSpacing.h2 / 2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppSpacing.r16),
                              child: Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  BillImage(path: record.billThumbPath ?? record.billPhotoPath!),
                                  Positioned(
                                    right: AppSpacing.w4,
                                    bottom: AppSpacing.h4,
                                    // Dark in both themes: it must read on a white receipt.
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(color: AppPalette.dark.background.withValues(alpha: AppPalette.badgeOpacity), shape: BoxShape.circle),
                                      child: Padding(
                                        padding: EdgeInsets.all(AppSpacing.w4),
                                        child: AppIcon(AppIcons.zoom, size: AppIconSize.small, color: AppPalette.dark.ink),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.h12),
                  ],
                  Text(l10n.detailEditHint, style: AppTypography.caption(palette)),
                  SizedBox(height: AppSpacing.h8),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        _EditRow(
                          label: l10n.detailAmount,
                          value: MoneyUtils.format(record.amount),
                          onTap: () => _editAmount(context, ref, record),
                        ),
                        const AppDivider(),
                        _EditRow(
                          label: l10n.detailCategory,
                          value: '${record.isIncome ? l10n.addIncome : l10n.addExpense} · ${record.categoryName}',
                          onTap: () => _editCategory(context, ref, record),
                        ),
                        const AppDivider(),
                        _EditRow(
                          label: l10n.detailWallet,
                          value: wallets.where((Wallet w) => w.id == record.walletId).firstOrNull?.name ?? record.walletId,
                          leading: WalletMark(walletId: record.walletId),
                          onTap: () => _editWallet(context, ref, record, wallets),
                        ),
                        const AppDivider(),
                        _EditRow(
                          label: l10n.detailWhen,
                          value: short.format(record.occurredAt),
                          onTap: () => _editWhen(context, ref, record),
                        ),
                        const AppDivider(),
                        _EditRow(
                          label: l10n.detailNote,
                          value: record.note.isEmpty ? l10n.detailNoNote : record.note,
                          onTap: () => _editNote(context, ref, record),
                        ),
                        const AppDivider(),
                        AppRow(
                          label: l10n.detailStatus,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              _Value(record.isPending ? l10n.statusPending : l10n.statusPaid),
                              SizedBox(width: AppSpacing.w4),
                              // Not editable, so no chevron. A paid expense shows the verified mark of its list row after "Đã trả", in the chevron's place;
                              // otherwise that space stays empty so the value lines up with the rows above.
                              ExcludeSemantics(
                                child: !record.isPending && !record.isIncome
                                    ? AppIcon(AppIcons.paid, size: AppIconSize.small, color: palette.primary)
                                    : Opacity(opacity: 0, child: AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.h16),
                  Center(
                    child: TextButton(
                      onPressed: () => _delete(context, ref, record),
                      child: Text(l10n.detailDeleteLink, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _editAmount(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final int? amount = await TransactionEditSheets.amount(context, record.amount);

    if (amount == null || amount == record.amount || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(amount: amount));
  }

  Future<void> _editCategory(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final Category? category = await TransactionEditSheets.category(context, record);

    if (category == null || category.id == record.categoryId || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().withCategory(category.id, category.name, category.iconKey, category.role, category.kind, tone: category.tone));
  }

  Future<void> _editWallet(BuildContext context, WidgetRef ref, TransactionRecord record, List<Wallet> wallets) async {
    final String? walletId = await TransactionEditSheets.wallet(context, wallets, record.walletId);

    if (walletId == null || walletId == record.walletId || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(walletId: walletId));
  }

  Future<void> _editWhen(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final DateTime? occurredAt = await TransactionEditSheets.when(context, record.occurredAt);

    if (occurredAt == null || occurredAt == record.occurredAt || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(occurredAt: occurredAt));
  }

  Future<void> _editNote(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final String? note = await TransactionEditSheets.note(context, record.note);

    if (note == null || note == record.note || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(note: note));
  }

  /// Every edit lands here: save, re-check the budget, refresh the screen.
  Future<void> _save(BuildContext context, WidgetRef ref, TransactionRecord record, TransactionDraft draft) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      final List<Category> categories =
          ref.read(monthCategoriesProvider((MonthUtils.keyOf(record.occurredAt), CategoryKind.expense))).value ?? const <Category>[];

      await ref.read(transactionActionsProvider).update(record, draft, categories: categories, l10n: l10n);
      ref.invalidate(transactionProvider(id));
      await AppMotion.success();
      if (context.mounted) AppNotice(message: l10n.editSaved).show(context);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'edit transaction failed', error, stackTrace, <String, Object?>{'id': record.id});
      await AppMotion.failure();
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    await PendingActions.confirm(context, ref, record);
    ref.invalidate(transactionProvider(id));
  }

  Future<void> _reject(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    await PendingActions.reject(context, ref, record);
    if (context.mounted) context.pop();
  }

  Future<void> _addPhoto(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ImageSource? source = await const AppSheet(child: _SourceSheet()).show<ImageSource>(context);

    if (source == null || !context.mounted) return;
    if (source == ImageSource.camera && !await PermissionGuard.ensure(context, ref, AppPermission.camera)) return;
    try {
      final XFile? picked = await ImagePicker().pickImage(source: source);

      if (picked == null) return;
      await ref.read(transactionActionsProvider).attachPhoto(record, await picked.readAsBytes(), toAlbum: ref.read(billAlbumProvider));
      ref.invalidate(transactionProvider(id));
      await AppMotion.success();
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.bills, 'attach photo failed', error, stackTrace, <String, Object?>{'transaction': record.id, 'source': source.name});
      await AppMotion.failure();
      if (context.mounted) AppNotice(message: l10n.photoFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _removePhoto(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    try {
      await ref.read(transactionActionsProvider).removePhoto(record);
      ref.invalidate(transactionProvider(id));
    } catch (error) {
      // Logged with its stack by the repository.
      if (context.mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(
      title: l10n.detailDeleteTitle,
      body: l10n.detailDeleteBody,
      confirmLabel: l10n.commonDelete,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(transactionActionsProvider).delete(record);
      if (!context.mounted) return;
      AppNotice(message: l10n.homeDeleted).show(context);
      context.pop();
    } catch (error) {
      // Logged with its stack by the repository.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// A field that opens its edit sheet; the chevron says it can be changed.
class _EditRow extends StatelessWidget {
  const _EditRow({required this.label, required this.value, required this.onTap, this.leading});

  final String label;
  final String value;

  /// Before the value, such as the wallet's logo.
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: AppRow(
          label: label,
          onTap: onTap,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (leading case final Widget mark) ...<Widget>[mark, SizedBox(width: AppSpacing.w8)],
              _Value(value),
              SizedBox(width: AppSpacing.w4),
              AppIcon(AppIcons.chevron, size: AppIconSize.small, color: context.palette.muted),
            ],
          ),
        ),
      );
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
        child: Text(text, textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(context.palette)),
      );
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: AppButton(label: l10n.detailCamera, icon: AppIcons.camera, onPressed: () => context.pop(ImageSource.camera)),
          ),
          SizedBox(height: AppSpacing.actionGap),
          SizedBox(
            width: double.infinity,
            child: AppButton(label: l10n.detailLibrary, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: () => context.pop(ImageSource.gallery)),
          ),
        ],
      ),
    );
  }
}
