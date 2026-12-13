import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../qr/domain/bank_directory.dart';

/// A payment source's square mark, drawn wherever its name is shown: a bank's or e-wallet's own app icon, the way
/// it looks on the home screen. Apple Pay keeps its black mark; cash, a wallet with no bank behind it and a bank
/// with no app keep the plain icon on a soft tile. Every mark is the same square, so names beside them line up.
class WalletMark extends StatelessWidget {
  /// A wallet by id: a seeded bank or e-wallet shows its bank's app icon.
  const WalletMark({super.key, required this.walletId, this.size}) : bin = null;

  /// A bank by BIN, as a transfer code names it.
  const WalletMark.bank({super.key, required String this.bin, this.size}) : walletId = '';

  /// Apple Pay is a way to log, not a seeded wallet; it shares the mark.
  static const String applePay = 'applepay';

  /// Corner radius as a share of the side, close to the home screen's app icon shape.
  static const double cornerRatio = 0.24;

  final String walletId;
  final String? bin;

  /// Side of the square; defaults to [AppSpacing.walletMark].
  final double? size;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final double side = size ?? AppSpacing.walletMark;
    final BorderRadius radius = BorderRadius.circular(side * cornerRatio);

    if (walletId == applePay) {
      return _Tile(
        side: side,
        radius: radius,
        color: AppPalette.applePayBlack,
        child: Icon(Icons.apple, size: side * 0.62, color: AppPalette.onBrand),
      );
    }

    final BankApp? bank = bin != null ? BankDirectory.byBin(bin) : BankDirectory.byWallet(walletId);

    if (bank?.logoAsset case final String asset) {
      return _Tile(
        side: side,
        radius: radius,
        color: AppPalette.qrPaper,
        border: palette.line,
        child: Image.asset(asset, width: side, height: side, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
      );
    }

    return _Tile(
      side: side,
      radius: radius,
      color: palette.accentSoft,
      child: AppIcon(bin != null || bank != null ? AppIcons.bank : AppIcons.forWallet(walletId), size: AppIconSize.small, color: palette.primary),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.side, required this.radius, required this.color, required this.child, this.border});

  final double side;
  final BorderRadius radius;
  final Color color;
  final Color? border;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // The name is always written beside its mark, so the tile itself is decoration.
    child: Container(
      width: side,
      height: side,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: border == null ? null : BoxDecoration(borderRadius: radius, border: Border.all(color: border!, width: 0.5)),
      decoration: BoxDecoration(color: color, borderRadius: radius),
      alignment: Alignment.center,
      child: child,
    ),
  );
}
