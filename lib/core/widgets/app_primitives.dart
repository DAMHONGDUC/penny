import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_typography.dart';
import '../utils/money_utils.dart';

// The smallest shared pieces, drawn by the design kit.
typedef AppIcon = SDIcon;
typedef AppCard = SDCard;
typedef AppEditIcon = SDEditIcon;
typedef AppDivider = SDDivider;
typedef AppErrorLine = SDErrorLine;
typedef AppRoundButton = SDRoundButton;
typedef AppLoading = SDLoading;

/// A big amount with a smaller, muted currency sign after it (02, 04, 06, 07): the figure is what the eye lands on.
class AmountText extends StatelessWidget {
  const AmountText({super.key, required this.amount, required this.style, this.negative = false, this.sign = ''});

  final int amount;
  final TextStyle style;

  /// Draws "−" before the figure; [amount] is shown as its absolute value.
  final bool negative;

  /// An explicit sign such as "+" or "−", used instead of [negative].
  final String sign;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final String prefix = sign.isNotEmpty ? sign : (negative ? '−' : '');
    final TextStyle suffixStyle = AppTypography.title(palette).copyWith(color: palette.muted, letterSpacing: 0);

    return Text.rich(
      TextSpan(
        text: '$prefix${MoneyUtils.format(amount.abs())}',
        style: style.copyWith(fontFeatures: AppTypography.tabular),
        children: <InlineSpan>[TextSpan(text: ' ${AppLocalizations.of(context).currencySuffix}', style: suffixStyle)],
      ),
      maxLines: 1,
    );
  }
}
