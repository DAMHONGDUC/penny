import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_option_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payment_methods/presentation/wallet_mark.dart';
import '../../domain/transaction_platform.dart';
import 'row_value.dart';

/// A platform's square tile: its letters on the brand's colour, the same shape and size as a source's mark.
class PlatformMark extends StatelessWidget {
  const PlatformMark({super.key, required this.platform, this.size});

  final TransactionPlatform platform;

  /// Side of the square; defaults to [AppSpacing.walletMark].
  final double? size;

  @override
  Widget build(BuildContext context) {
    final double side = size ?? AppSpacing.walletMark;
    final Color color = Color(platform.color);
    // Light brands (Be's yellow) take dark letters; the rest white.
    final Color ink = color.computeLuminance() > 0.5 ? AppPalette.applePayBlack : AppPalette.onBrand;

    return ExcludeSemantics(
      child: Container(
        width: side,
        height: side,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(side * WalletMark.cornerRatio)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.all(side * 0.12),
            child: Text(platform.mark, style: AppTypography.captionStrong(context.palette).copyWith(color: ink, height: 1)),
          ),
        ),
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
