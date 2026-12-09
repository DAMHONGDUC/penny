import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../domain/entities/transaction_record.dart';

/// The wallet in use, opening a menu of the others.
class WalletPicker extends StatelessWidget {
  const WalletPicker({super.key, required this.wallets, required this.selectedId, required this.onChanged});

  final List<Wallet> wallets;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Wallet? selected = wallets.where((Wallet wallet) => wallet.id == selectedId).firstOrNull;

    return PopupMenuButton<String>(
      initialValue: selectedId,
      onSelected: onChanged,
      color: palette.surface,
      itemBuilder: (BuildContext _) => <PopupMenuEntry<String>>[
        for (final Wallet wallet in wallets) PopupMenuItem<String>(value: wallet.id, child: Text(wallet.name, style: AppTypography.body(palette))),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(selected?.name ?? '', style: AppTypography.bodyStrong(palette)),
          AppIcon(AppIcons.chevron, color: palette.muted),
        ],
      ),
    );
  }
}
