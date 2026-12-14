import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_option_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../domain/transaction_platform.dart';
import 'row_value.dart';

/// A platform's app icon on the same square tile as a bank's, so the two marks read as one set.
class PlatformMark extends StatelessWidget {
  const PlatformMark({super.key, required this.platform, this.size});

  final TransactionPlatform platform;

  /// Side of the square; defaults to [AppSpacing.walletMark].
  final double? size;

  @override
  Widget build(BuildContext context) {
    final double side = size ?? AppSpacing.walletMark;
    final BorderRadius radius = BorderRadius.circular(side * WalletMark.cornerRatio);

    // The name is always written beside it or read out by the row, so the tile is decoration.
    return ExcludeSemantics(
      child: Container(
        width: side,
        height: side,
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(borderRadius: radius, border: Border.all(color: context.palette.line, width: 0.5)),
        decoration: BoxDecoration(color: AppPalette.qrPaper, borderRadius: radius),
        child: Image.asset(platform.logoAsset, width: side, height: side, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
      ),
    );
  }
}

/// The platform row's value: the picked one's mark and name, or "None"; a tap opens [PlatformSheet].
class PlatformValue extends StatelessWidget {
  const PlatformValue({super.key, required this.platformId});

  final String? platformId;

  @override
  Widget build(BuildContext context) {
    final TransactionPlatform? platform = TransactionPlatforms.byId(platformId);

    return RowValue(
      platform?.name ?? AppLocalizations.of(context).platformNone,
      placeholder: platform == null,
      leading: platform == null ? null : PlatformMark(platform: platform, size: AppSpacing.walletMarkRow),
    );
  }
}

/// Every platform in a sheet, "None" first; a pick saves at once and closes it.
abstract final class PlatformSheet {
  /// The picked id inside a record, `(id: null)` for "None"; null when the sheet is closed without a pick.
  static Future<({String? id})?> show(BuildContext context, String? current) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? picked = await AppOptionSheet<String>(
      title: l10n.detailPlatform,
      selected: current ?? _none,
      options: <AppOption<String>>[
        AppOption<String>(_none, l10n.platformNone),
        for (final TransactionPlatform platform in TransactionPlatforms.all)
          AppOption<String>(platform.id, platform.name, leading: PlatformMark(platform: platform)),
      ],
    ).show(context);

    if (picked == null) return null;

    return (id: picked == _none ? null : picked);
  }

  /// "None" in the sheet; never stored.
  static const String _none = '';
}
