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

/// Surface + radius, flat: no shadow ever (owner's rule: nothing hovers), a hairline edge where the card matches the page.
/// No padding and no margin: the content and the parent own those.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.color, this.onTap, this.radius, this.outline});

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  /// Corner radius; cards are 24, single rows 20.
  final double? radius;

  /// A stroke in this colour around the card, marking it out, such as an amount input in its amount's colour.
  final Color? outline;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius corners = BorderRadius.circular(radius ?? AppSpacing.r24);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: corners,
        // A white card on the white light page needs an edge.
        border: switch (outline) {
          final Color edge => Border.all(color: edge, width: AppSpacing.stroke),
          null => palette.surface == palette.background ? Border.all(color: palette.line, width: AppSpacing.hairline) : null,
        },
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

/// The pencil inside a card at the end of a typed field (text, amount); picked fields keep their chevron.
/// [active] while its editor is open. Read by its row, never on its own.
class AppEditIcon extends StatelessWidget {
  const AppEditIcon({super.key, this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: AppIcon(AppIcons.edit, size: AppIconSize.small, color: active ? context.palette.primary : context.palette.muted),
      );
}

/// A hairline across the card's whole width, between rows or parts of one card. It takes exactly the space it draws.
/// [indent] starts it later, as under a list row's text rather than its icon.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsetsDirectional.only(start: indent),
        child: SizedBox(
          height: AppSpacing.hairline,
          width: double.infinity,
          child: ColoredBox(color: context.palette.line),
        ),
      );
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

/// 40 round surface button, flat like a card: back, close, search in the designs. The tap area is 44.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({super.key, required this.icon, required this.label, required this.onTap, this.badge = 0, this.iconColor});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// A count worn on the button's top-right corner; 0 shows none, above 9 reads "9+".
  final int badge;

  /// The icon's colour, such as red for Delete; null is the ink.
  final Color? iconColor;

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
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              Center(
            child: context.look.glass
                ? AppGlass(
                    borderRadius: BorderRadius.circular(AppSpacing.rowIcon / 2),
                    shine: false,
                    child: SizedBox.square(
                      dimension: AppSpacing.rowIcon,
                      child: Center(child: AppIcon(icon, size: AppIconSize.small, color: iconColor)),
                    ),
                  )
                : Container(
                    width: AppSpacing.rowIcon,
                    height: AppSpacing.rowIcon,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      shape: BoxShape.circle,
                      border: palette.surface == palette.background ? Border.all(color: palette.line, width: AppSpacing.hairline) : null,
                    ),
                    child: Center(child: AppIcon(icon, size: AppIconSize.small, color: iconColor)),
                  ),
              ),
              if (badge > 0)
                Positioned(
                  top: AppSpacing.h2,
                  right: AppSpacing.w2,
                  child: _CountBadge(count: badge),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small red count on a round button.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final double size = AppSpacing.w16;

    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
      decoration: BoxDecoration(color: palette.danger, borderRadius: BorderRadius.circular(AppSpacing.rPill), border: Border.all(color: palette.background, width: AppSpacing.h2 / 2)),
      alignment: Alignment.center,
      child: Text(count > 9 ? '9+' : '$count', style: AppTypography.captionStrong(palette).copyWith(color: palette.onPrimary, fontSize: AppSpacing.sp12 - 2.sp, height: 1)),
    );
  }
}
