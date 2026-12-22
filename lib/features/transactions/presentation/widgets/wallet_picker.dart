import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../domain/entities/transaction_record.dart';
import 'row_value.dart';
import 'transaction_edit_sheets.dart';

/// The wallet row: [label], then the wallet in use. A tap anywhere on the row opens the wallet sheet, the same one the detail screen uses.
class WalletPicker extends StatelessWidget {
  const WalletPicker({super.key, required this.label, required this.wallets, required this.selectedId, required this.onChanged});

  final String label;
  final List<Wallet> wallets;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final Wallet? selected = wallets.where((Wallet wallet) => wallet.id == selectedId).firstOrNull;

    return AppRow(
      label: label,
      onTap: () => unawaited(_pick(context)),
      trailing: RowValue(
        selected?.name ?? '',
        leading: selected == null ? null : WalletMark(walletId: selected.id, credit: selected.isCredit, size: AppSpacing.walletMarkRow),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final String? picked = await TransactionEditSheets.wallet(context, wallets, selectedId);

    if (picked != null && picked != selectedId) onChanged(picked);
  }
}
