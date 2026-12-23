import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_formats.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card_section.dart';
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
import '../domain/entities/transaction_place.dart';
import '../domain/entities/transaction_record.dart';
import '../../bills/providers.dart';
import '../providers.dart';
import 'widgets/place_picker.dart';
import 'widgets/platform_picker.dart';
import 'widgets/row_value.dart';
import 'widgets/transaction_cards.dart';
import 'widgets/category_picker_card.dart';
import 'widgets/transaction_edit_sheets.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/widgets/app_amount_input.dart';

/// One transaction in three cards, the amount first, each titled above it and editable on the screen (a pencil on a typed field, a chevron on a picked one): title and description, amount, then the rows
/// (category, source, time) that open a sheet, then the bill photo card. Delete is the bar's button.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionRecord? record = ref.watch(transactionProvider(id)).value;
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];

    // Watched here so the budget check after an edit has them ready; reading the future at save time never resolves.
    if (record != null) ref.watch(monthCategoriesProvider((MonthUtils.keyOf(record.occurredAt), CategoryKind.expense)));

    return Scaffold(
      backgroundColor: palette.background,
      // Delete is the bar's own button; the photo is managed in the body.
      appBar: AppHeaderBar(
        title: l10n.detailTitle,
        actions: <Widget>[if (record != null) AppRoundButton(icon: AppIcons.delete, label: l10n.commonDelete, onTap: () => _delete(context, ref, record), iconColor: palette.danger)],
      ),
      bottomNavigationBar: record == null || !record.isPending
          ? null
          : AppBottomActions(
              actions: <Widget>[
                AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.secondary, onPressed: () => _reject(context, ref, record)),
                AppButton(label: l10n.pendingPaid, onPressed: () => _confirm(context, ref, record)),
              ],
            ),
      body: record == null
          ? const SizedBox.shrink()
          : SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h32),
                children: <Widget>[
                    TransactionAmountCard(
                      amount: record.amount,
                      title: record.isFixedBill
                          ? '${l10n.detailAmount} · ${record.isIncome ? l10n.addIncome : l10n.addExpense} · ${l10n.fixedBillsTitle}'
                          : '${l10n.detailAmount} · ${record.isIncome ? l10n.addIncome : l10n.addExpense}',
                      amountKind: AmountKind.of(income: record.isIncome, fixed: record.isFixedBill),
                      onChanged: (int _) {},
                      onCommit: (int amount) => _editAmount(context, ref, record, amount),
                    ),
                  SizedBox(height: AppSpacing.h12),
                  TransactionTextCard(
                    title: record.title,
                    note: record.note,
                    onChanged: (String title, String note) {},
                    onCommit: (String title, String note) => _editText(context, ref, record, title, note),
                  ),
                  SizedBox(height: AppSpacing.h12),
                  // The category in a card of its own; a tile saves the pick at once.
                  CategoryPickerCard(
                    kind: record.kind,
                    at: record.occurredAt,
                    selectedId: record.categoryId,
                    onSelected: (Category category) => _editCategory(context, ref, record, category),
                  ),
                  SizedBox(height: AppSpacing.h12),
                  TransactionInfoCard(
                    title: l10n.transactionInfoHeader,
                    rows: <Widget>[
                      AppRow(
                        label: l10n.detailWallet,
                        onTap: () => _editWallet(context, ref, record, wallets),
                        trailing: RowValue(
                          wallets.where((Wallet w) => w.id == record.walletId).firstOrNull?.name ?? record.walletId,
                          leading: WalletMark(walletId: record.walletId, size: AppSpacing.walletMarkRow),
                        ),
                      ),
                      AppRow(label: l10n.detailPlatform, onTap: () => _editPlatform(context, ref, record), trailing: PlatformValue(platformId: record.platformId)),
                      AppRow(label: l10n.detailPlace, onTap: () => _editPlace(context, ref, record), trailing: PlaceValue(place: record.place)),
                      AppRow(
                        label: l10n.detailStatus,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _Value(record.isPending ? l10n.statusPending : l10n.statusPaid),
                            SizedBox(width: AppSpacing.w4),
                            // Not editable, so no chevron. A paid expense shows the verified mark of its list row after Paid, in the chevron's place;
                            // otherwise that space stays empty so the value lines up with the rows above.
                            ExcludeSemantics(
                              child: !record.isPending && !record.isIncome
                                  ? AppIcon(AppIcons.paid, size: AppIconSize.small, color: palette.income)
                                  : Opacity(
                                      opacity: 0,
                                      child: AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.h12),
                  // The date and the time in a card of their own: the calendar for the day, the wheels for the time.
                  TransactionInfoCard(
                    title: l10n.detailWhen,
                    rows: <Widget>[
                      AppRow(
                        label: l10n.addDate,
                        onTap: () => _editDate(context, ref, record),
                        trailing: RowValue(AppDateFormats.day.format(record.occurredAt)),
                      ),
                      AppRow(
                        label: l10n.detailTime,
                        onTap: () => _editTime(context, ref, record),
                        trailing: RowValue(AppDateFormats.time.format(record.occurredAt)),
                      ),
                    ],
                  ),
                  // The bill photo in its own card: add one, or view, change and remove it, all in the body.
                  if (ref.watch(billPhotosProvider)) ...<Widget>[
                    SizedBox(height: AppSpacing.h16),
                    AppCardSection(
                      title: l10n.detailBill,
                      child: record.billPhotoPath == null
                          ? AppRow(
                              label: l10n.detailAddPhoto,
                              emphasized: true,
                              onTap: () => _addPhoto(context, ref, record),
                              trailing: AppIcon(AppIcons.camera, color: palette.primary),
                            )
                          : Column(
                              children: <Widget>[
                                Padding(
                                  padding: EdgeInsets.all(AppSpacing.w16),
                                  // A thumbnail only: the full photo opens on tap.
                                  child: Align(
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
                                                    decoration: BoxDecoration(
                                                      color: AppPalette.dark.background.withValues(alpha: AppPalette.badgeOpacity),
                                                      shape: BoxShape.circle,
                                                    ),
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
                                ),
                                const AppDivider(),
                                AppRow(
                                  label: l10n.detailReplace,
                                  emphasized: true,
                                  onTap: () => _addPhoto(context, ref, record),
                                  trailing: AppIcon(AppIcons.camera, color: palette.primary),
                                ),
                                const AppDivider(),
                                AppRow(
                                  label: l10n.detailRemovePhoto,
                                  emphasized: true,
                                  onTap: () => _removePhoto(context, ref, record),
                                  trailing: AppIcon(AppIcons.delete, color: palette.danger),
                                ),
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Future<void> _editAmount(BuildContext context, WidgetRef ref, TransactionRecord record, int amount) async {
    if (amount == record.amount) return;
    await _save(context, ref, record, record.toDraft().copyWith(amount: amount));
  }

  Future<void> _editCategory(BuildContext context, WidgetRef ref, TransactionRecord record, Category category) async {
    if (category.id == record.categoryId) return;
    await _save(
      context,
      ref,
      record,
      record.toDraft().withCategory(category.id, category.name, category.iconKey, category.role, category.kind, tone: category.tone),
    );
  }

  Future<void> _editWallet(BuildContext context, WidgetRef ref, TransactionRecord record, List<Wallet> wallets) async {
    final String? walletId = await TransactionEditSheets.wallet(context, wallets, record.walletId);

    if (walletId == null || walletId == record.walletId || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(walletId: walletId));
  }

  Future<void> _editPlatform(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final ({String? id})? picked = await PlatformSheet.show(context, record.platformId);

    if (picked == null || picked.id == record.platformId || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(platform: picked));
  }

  Future<void> _editPlace(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final ({TransactionPlace? value})? picked = await PlaceSheet.show(context, record.place);

    if (picked == null || picked.value == record.place || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(place: picked));
  }

  Future<void> _editDate(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final DateTime? picked = await TransactionEditSheets.day(context, record.occurredAt);

    if (picked == null || picked == record.occurredAt || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(occurredAt: picked));
  }

  Future<void> _editTime(BuildContext context, WidgetRef ref, TransactionRecord record) async {
    final DateTime? picked = await TransactionEditSheets.time(context, record.occurredAt);

    if (picked == null || picked == record.occurredAt || !context.mounted) return;
    await _save(context, ref, record, record.toDraft().copyWith(occurredAt: picked));
  }

  Future<void> _editText(BuildContext context, WidgetRef ref, TransactionRecord record, String title, String note) async {
    if (title == record.title && note == record.note) return;
    await _save(context, ref, record, record.toDraft().copyWith(title: title, note: note));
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
      AppLogger.error(LogFlow.transactions, 'transaction/edit', 'could not save the edited transaction', error, stackTrace, <String, Object?>{'id': record.id});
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
      AppLogger.error(LogFlow.bills, 'photo/attach', 'could not attach the bill photo', error, stackTrace, <String, Object?>{'transaction': record.id, 'source': source.name});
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
    // No confirm dialog: the user asked for one tap to delete.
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

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: AppSpacing.valueMaxWidth),
      child: Text(text, textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong(context.palette)),
    );
  }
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
            child: AppButton(
              label: l10n.detailLibrary,
              variant: AppButtonVariant.secondary,
              icon: AppIcons.photo,
              onPressed: () => context.pop(ImageSource.gallery),
            ),
          ),
        ],
      ),
    );
  }
}
