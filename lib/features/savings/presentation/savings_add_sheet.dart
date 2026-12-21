import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_form_errors.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/presentation/widgets/transaction_cards.dart';
import '../../transactions/presentation/widgets/wallet_picker.dart';
import '../../../core/widgets/app_amount_input.dart';

/// What the add sheet hands back: how much went into the pot, and from which wallet.
typedef SavingsEntry = ({int amount, String walletId});

/// Records more into a pot: the amount card and the source row are the ones Add transaction uses, so both read the same.
/// Opened from the pot screen's bottom action; returns null when closed without saving.
class SavingsAddSheet extends StatefulWidget {
  const SavingsAddSheet({super.key, required this.savings, required this.wallets, required this.walletId});

  /// Savings or investing; sets the title and the button.
  final bool savings;
  final List<Wallet> wallets;

  /// The wallet picked first: the last one used, else the first.
  final String walletId;

  static Future<SavingsEntry?> show(BuildContext context, {required bool savings, required List<Wallet> wallets, required String walletId}) => AppSheet(
    child: SavingsAddSheet(savings: savings, wallets: wallets, walletId: walletId),
  ).show<SavingsEntry>(context);

  @override
  State<SavingsAddSheet> createState() => _SavingsAddSheetState();
}

class _SavingsAddSheetState extends State<SavingsAddSheet> {
  int _amount = 0;
  late String _walletId = widget.walletId;
  bool _showErrors = false;
  final GlobalKey _amountAnchor = GlobalKey();

  void _add() {
    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.budget, <AppFormCheck>[(missing: _amount == 0, key: _amountAnchor)])) return;
    Navigator.of(context).pop<SavingsEntry>((amount: _amount, walletId: _walletId));
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.savings ? l10n.savingsAddCard : l10n.investAddCard, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h16),
        AppFormErrors.anchor(_amountAnchor),
        TransactionAmountCard(
          showEditIcon: false,
          title: l10n.savingsAmountLabel,
          amount: _amount,
          autofocus: true,
          amountKind: AmountKind.expense,
          onChanged: (int amount) => setState(() => _amount = amount),
        ),
        if (_showErrors && _amount == 0) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.addAmountMissing)],
        SizedBox(height: AppSpacing.h12),
        TransactionInfoCard(
          title: l10n.transactionInfoHeader,
          rows: <Widget>[
            WalletPicker(
              label: l10n.savingsSourceLabel,
              wallets: widget.wallets,
              selectedId: _walletId,
              onChanged: (String id) => setState(() => _walletId = id),
            ),
          ],
        ),
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            AppButton(
              label: widget.savings ? l10n.savingsAdd : l10n.investAdd,
              onPressed: _add,
            ),
          ],
        ),
      ],
    );
  }
}
