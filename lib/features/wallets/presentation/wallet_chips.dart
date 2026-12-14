import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_chip_strip.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../payment_methods/presentation/wallet_mark.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../domain/wallet_group.dart';

/// Sources as a sideways row of chips inside a card, so a pick never leaves the screen; the last chip adds a new
/// source and picks it.
class WalletChips extends ConsumerWidget {
  const WalletChips({super.key, required this.selectedId, required this.onChanged});

  final String? selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = WalletGroup.offered(ref.watch(walletsProvider).value ?? const <Wallet>[], keep: <String?>[selectedId]);

    return ChipStrip(
      children: <Widget>[
        for (final Wallet w in wallets)
          AppChoiceChip(
            label: w.name,
            leading: WalletMark(walletId: w.id, size: AppSpacing.walletMarkSmall, credit: w.isCredit),
            selected: w.id == selectedId,
            onTap: () => onChanged(w.id),
          ),
        AppChoiceChip(
          label: l10n.walletAdd,
          leading: AppIcon(AppIcons.add, size: AppIconSize.small, color: palette.muted),
          selected: false,
          onTap: () async {
            final String? id = await context.push<String>(AppRoutes.addWallet);

            if (id != null) onChanged(id);
          },
        ),
      ],
    );
  }
}
