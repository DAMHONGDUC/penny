import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import '../utils/money_utils.dart';
import '../../l10n/app_localizations.dart';
import 'app_glass.dart';

/// Icon at a size from [AppIconSize]; never a raw `Icon` in feature code.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = AppIconSize.medium, this.color, this.semanticLabel});

  final IconData icon;
  final AppIconSize size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(icon, size: size.value.r, color: color ?? context.palette.ink, semanticLabel: semanticLabel);
}

/// Surface + radius + soft shadow. No padding and no margin: the content and the parent own those.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.onTap, this.radius});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  /// Corner radius; cards are 24, single rows 20.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius corners = BorderRadius.circular(radius ?? AppSpacing.r24);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: corners,
        boxShadow: palette.cardShadow,
        // A white card on the white light page needs an edge besides its shadow.
        border: palette.surface == palette.background ? Border.all(color: palette.line, width: AppSpacing.hairline) : null,
      ),
      // Clipped, so a pressed row inside (its first or last) keeps the card's rounded corners.
      child: ClipRRect(
        borderRadius: corners,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(borderRadius: corners, onTap: onTap, child: child),
        ),
      ),
    );
  }
}

/// A hairline that takes exactly the space it draws; placed between items only.
class AppDivider extends StatelessWidget {
  /// Between rows of one group: starts where the row's text starts (iOS inset), so leading icons stay one column.
  const AppDivider({super.key, this.inset});

  /// Across the whole width: a break between two parts of one card.
  const AppDivider.full({super.key}) : inset = 0;

  /// Left inset; null is a plain row's text start ([AppSpacing.dividerInset]).
  final double? inset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: inset ?? AppSpacing.dividerInset),
      child: SizedBox(height: AppSpacing.hairline, width: double.infinity, child: ColoredBox(color: context.palette.line)),
    );
  }
}

/// A form error: an icon and red text, so colour is not the only signal.
class AppErrorLine extends StatelessWidget {
  const AppErrorLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      children: <Widget>[
        AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger),
        SizedBox(width: AppSpacing.w4),
        Text(text, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
      ],
    );
  }
}

/// A big amount with a smaller, muted "đ" after it (02, 04, 06, 07): the figure is what the eye lands on.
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

/// 40 round surface button with the card's soft shadow: back, close, search in the designs. The tap area is 44.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.touchTarget / 2,
        child: SizedBox.square(
          dimension: AppSpacing.touchTarget,
          child: Center(
            child: context.look.glass
                ? AppGlass(
                    borderRadius: BorderRadius.circular(AppSpacing.rowIcon / 2),
                    shadow: GlassShadow.card,
                    shine: false,
                    child: SizedBox.square(dimension: AppSpacing.rowIcon, child: Center(child: AppIcon(icon, size: AppIconSize.small))),
                  )
                : Container(
                    width: AppSpacing.rowIcon,
                    height: AppSpacing.rowIcon,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      shape: BoxShape.circle,
                      boxShadow: palette.cardShadow,
                    ),
                    child: Center(child: AppIcon(icon, size: AppIconSize.small)),
                  ),
          ),
        ),
      ),
    );
  }
}

/// [AppRoundButton] with its label beside the icon, for an action the icon alone would not explain.
class AppPillButton extends StatelessWidget {
  const AppPillButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Widget content = Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(icon, size: AppIconSize.small),
          SizedBox(width: AppSpacing.w8),
          Text(label, style: AppTypography.captionStrong(palette).copyWith(color: palette.ink)),
        ],
      ),
    );

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
          child: Center(
            widthFactor: 1,
            child: context.look.glass
                ? AppGlass(
                    borderRadius: BorderRadius.circular(AppSpacing.rPill),
                    shadow: GlassShadow.card,
                    shine: false,
                    child: SizedBox(height: AppSpacing.rowIcon, child: content),
                  )
                : Container(
                    height: AppSpacing.rowIcon,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.rPill),
                      boxShadow: palette.cardShadow,
                    ),
                    child: content,
                  ),
          ),
        ),
      ),
    );
  }
}
