import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/transaction_record.dart';
import 'row_value.dart';
import 'transaction_edit_sheets.dart';

/// The wallet in use; a tap opens the wallet sheet, the same one the detail screen uses.
class WalletPicker extends StatelessWidget {
  const WalletPicker({super.key, required this.wallets, required this.selectedId, required this.onChanged});

  final List<Wallet> wallets;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final Wallet? selected = wallets.where((Wallet wallet) => wallet.id == selectedId).firstOrNull;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => unawaited(_pick(context)),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
        child: Center(
          widthFactor: 1,
          child: RowValue(
            selected?.name ?? '',
            leading: selected == null ? null : WalletMark(walletId: selected.id, credit: selected.isCredit, size: AppSpacing.walletMarkRow),
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final String? picked = await TransactionEditSheets.wallet(context, wallets, selectedId);

    if (picked != null && picked != selectedId) onChanged(picked);
  }
}
