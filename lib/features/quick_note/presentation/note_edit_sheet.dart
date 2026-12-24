import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_draggable_sheet.dart';
import '../../../core/widgets/app_form_errors.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/presentation/widgets/category_picker_card.dart';
import '../../transactions/presentation/widgets/transaction_cards.dart';
import '../../transactions/presentation/widgets/wallet_picker.dart';
import '../../transactions/providers.dart';
import '../domain/note_draft.dart';

/// What the user chose on [NoteEditSheet]; closing it chooses nothing, and what was changed stays on the card.
enum NoteEditAction { save, more }

/// The basics of a transaction just read: amount, title, category and source, changed in place and saved from here.
class NoteEditSheet extends ConsumerStatefulWidget {
  const NoteEditSheet({super.key, required this.draft, required this.defaultWalletId});

  final NoteDraft draft;
  final String defaultWalletId;

  /// [onExpand] runs when the sheet is dragged to the top; it opens the add screen, and the sheet then leaves.
  static Future<NoteEditAction?> show(BuildContext context, {required NoteDraft draft, required String defaultWalletId, required VoidCallback onExpand}) =>
      AppDraggableSheet(onExpand: onExpand, child: NoteEditSheet(draft: draft, defaultWalletId: defaultWalletId)).show<NoteEditAction>(context);

  @override
  ConsumerState<NoteEditSheet> createState() => _NoteEditSheetState();
}

class _NoteEditSheetState extends ConsumerState<NoteEditSheet> {
  final GlobalKey _amountAnchor = GlobalKey();
  final GlobalKey _categoryAnchor = GlobalKey();
  bool _showErrors = false;

  /// Kept apart from the draft, which never takes an emptied amount.
  late int _amount = _draft.amount;

  NoteDraft get _draft => widget.draft;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    final Category? category = _draft.category;

    // Dragged taller than its content, the sheet keeps the buttons at its foot.
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(l10n.quickNoteCheckTitle, style: AppTypography.title(context.palette)),
              SizedBox(height: AppSpacing.h16),
              Flexible(
                child: SingleChildScrollView(
                  primary: true,
                  physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppFormErrors.anchor(_amountAnchor),
                      TransactionAmountCard(
                        title: l10n.detailAmount,
                        amount: _amount,
                        amountKind: AmountKind.of(income: _draft.kind == CategoryKind.income),
                        showEditIcon: false,
                        onChanged: (int amount) => setState(() {
                          _amount = amount;
                          if (amount > 0) _draft.amount = amount;
                        }),
                      ),
                      if (_showErrors && _amount == 0) ...<Widget>[SizedBox(height: AppSpacing.h4), Center(child: AppErrorLine(text: l10n.addAmountMissing))],
                      SizedBox(height: AppSpacing.h12),
                      TransactionTextCard(
                        title: _draft.title,
                        note: '',
                        showNote: false,
                        showEditIcon: false,
                        onChanged: (String title, String _) => setState(() => _draft.title = title),
                      ),
                      SizedBox(height: AppSpacing.h12),
                      AppFormErrors.anchor(_categoryAnchor),
                      CategoryPickerCard(
                        kind: _draft.kind,
                        at: _draft.card.entry.at,
                        selectedId: category?.id,
                        onSelected: (Category picked) => setState(() {
                          _draft
                            ..category = picked
                            ..categoryPicked = true;
                        }),
                      ),
                      if (_showErrors && category == null) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addCategoryMissing)],
                      SizedBox(height: AppSpacing.h12),
                      AppCard(
                        child: WalletPicker(
                          label: l10n.addWallet,
                          wallets: wallets,
                          selectedId: _draft.walletId ?? widget.defaultWalletId,
                          onChanged: (String id) => setState(() => _draft.walletId = id),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            AppButton(label: l10n.quickNoteMore, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop(NoteEditAction.more)),
            AppButton(label: l10n.commonSave, onPressed: _save),
          ],
        ),
      ],
    );
  }

  void _save() {
    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.quickNote, <AppFormCheck>[
      (missing: _amount == 0, key: _amountAnchor),
      (missing: _draft.category == null, key: _categoryAnchor),
    ])) {
      return;
    }
    Navigator.of(context).pop(NoteEditAction.save);
  }
}
