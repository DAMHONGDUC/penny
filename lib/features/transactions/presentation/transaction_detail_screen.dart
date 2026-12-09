import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/presentation/bill_image.dart';
import '../../categories/presentation/category_badge.dart';
import '../../qr/presentation/pending_section.dart';
import '../domain/entities/transaction_record.dart';
import '../providers.dart';

/// One transaction: its details, the pending answer, the bill photo, delete.
class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.id});

  static final DateFormat _when = DateFormat('dd/MM/yyyy · HH:mm');

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionRecord? record = ref.watch(transactionProvider(id)).value;
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.detailTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: record == null
          ? const SizedBox.shrink()
          : SafeArea(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  Center(child: CategoryBadge(iconKey: record.categoryIcon)),
                  SizedBox(height: AppSpacing.h8),
                  Center(
                    child: Text(
                      '${MoneyUtils.signed(record.amount, isIncome: record.isIncome)}${l10n.currencySuffix}',
                      style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular, color: record.isIncome ? palette.income : null),
                    ),
                  ),
                  SizedBox(height: AppSpacing.sectionGap),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppRow(label: l10n.detailCategory, trailing: _Value(record.categoryName)),
                        const AppDivider(),
                        AppRow(label: l10n.detailWallet, trailing: _Value(wallets.where((Wallet w) => w.id == record.walletId).firstOrNull?.name ?? record.walletId)),
                        const AppDivider(),
                        AppRow(label: l10n.detailWhen, trailing: _Value(_when.format(record.occurredAt))),
                        if (record.note.isNotEmpty) ...<Widget>[const AppDivider(), AppRow(label: l10n.detailNote, trailing: _Value(record.note))],
                        const AppDivider(),
                        AppRow(label: l10n.detailStatus, trailing: _Value(record.isPending ? l10n.statusPending : l10n.statusPaid)),
                      ],
                    ),
                  ),
                  if (record.isPending) ...<Widget>[
                    SizedBox(height: AppSpacing.h12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(label: l10n.pendingNotThis, variant: AppButtonVariant.secondary, onPressed: () => _reject(context, ref, record)),
                        ),
                        SizedBox(width: AppSpacing.w8),
                        Expanded(child: AppButton(label: l10n.pendingPaid, onPressed: () => _confirm(context, ref, record))),
                      ],
                    ),
                  ],
                  SizedBox(height: AppSpacing.sectionGap),
                  AppSectionHeader(l10n.detailBill),
                  SizedBox(height: AppSpacing.h8),
                  if (record.billPhotoPath != null) ...<Widget>[
                    Semantics(
                      button: true,
                      label: l10n.detailBill,
                      child: GestureDetector(
                        onTap: () => BillViewer.show(context, record.billPhotoPath!),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppSpacing.r20),
                          child: SizedBox(height: AppSpacing.billPreview, width: double.infinity, child: BillImage(path: record.billPhotoPath!)),
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.h8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(label: l10n.detailReplace, variant: AppButtonVariant.secondary, onPressed: () => _addPhoto(context, ref, record)),
                        ),
                        SizedBox(width: AppSpacing.w8),
                        Expanded(child: AppButton(label: l10n.detailRemovePhoto, variant: AppButtonVariant.text, onPressed: () => _removePhoto(context, ref, record))),
                      ],
                    ),
                  ] else
                    AppButton(label: l10n.detailAddPhoto, variant: AppButtonVariant.secondary, icon: AppIcons.camera, onPressed: () => _addPhoto(context, ref, record)),
                  SizedBox(height: AppSpacing.h32),
                  Center(child: AppButton(label: l10n.commonDelete, variant: AppButtonVariant.danger, icon: AppIcons.delete, onPressed: () => _delete(context, ref, record))),
                ],
              ),
            ),
    );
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

    if (source == null) return;
    try {
      final XFile? picked = await ImagePicker().pickImage(source: source);

      if (picked == null) return;
      await ref.read(transactionActionsProvider).attachPhoto(record, await picked.readAsBytes());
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
          SizedBox(height: AppSpacing.h8),
          SizedBox(
            width: double.infinity,
            child: AppButton(label: l10n.detailLibrary, variant: AppButtonVariant.secondary, icon: AppIcons.photo, onPressed: () => context.pop(ImageSource.gallery)),
          ),
        ],
      ),
    );
  }
}
