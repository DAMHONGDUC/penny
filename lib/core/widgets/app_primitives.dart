import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import '../utils/money_utils.dart';

// The smallest shared pieces, drawn by the design kit.
typedef AppIcon = SDIcon;
typedef AppCard = SDCard;
typedef AppEditIcon = SDEditIcon;
typedef AppDivider = SDDivider;
typedef AppErrorLine = SDErrorLine;
typedef AppLoading = SDLoading;

/// Back, close, search and the like: the kit's round button, or on Android a plain icon with no circle around it.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({super.key, required this.icon, required this.label, required this.onTap, this.badge = 0, this.iconColor});

  final IconData icon;
  final String label;

  /// Null dims the button and stops the tap.
  final VoidCallback? onTap;

  /// A count on the button's corner; 0 shows none.
  final int badge;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    if (!context.android) return SDRoundButton(icon: icon, label: label, onTap: onTap, badge: badge, iconColor: iconColor);

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? SDTheme.disabledOpacity : 1,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onTap,
            radius: AppSpacing.androidIconButton / 2,
            child: SizedBox.square(
              dimension: AppSpacing.androidIconButton,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  AppIcon(icon, color: iconColor),
                  if (badge > 0) Positioned(top: AppSpacing.h4, right: AppSpacing.w4, child: SDCountBadge(count: badge)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
