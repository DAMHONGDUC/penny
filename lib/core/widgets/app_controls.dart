import 'package:material_ui/material_ui.dart';
import 'package:system_design_v6/v6.dart';

import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_info_sheet.dart';
import 'app_primitives.dart';

// The one segmented control.
typedef AppSegment<T> = SdSegmentV6<T>;
typedef AppSegmented<T> = SdSegmentedV6<T>;

/// Label on the left, value or control on the right; one settings / form row.
class AppRow extends StatelessWidget {
  const AppRow({super.key, required this.label, this.subtitle, this.trailing, this.onTap, this.emphasized = false});

  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Label in ink rather than muted, for rows that are actions rather than fields.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final VoidCallback? action = onTap;

    return InkWell(
      // The field being typed in loses focus first, whatever the row then opens.
      onTap: action == null
          ? null
          : () {
              FocusManager.instance.primaryFocus?.unfocus();
              action();
            },
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSpacing.rowHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w20, vertical: AppSpacing.h8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(label, style: emphasized ? AppTypography.body(palette) : AppTypography.body(palette).copyWith(color: palette.muted)),
                    if (subtitle != null) SizedBox(height: AppSpacing.h2),
                    if (subtitle != null) Text(subtitle!, style: AppTypography.caption(palette)),
                  ],
                ),
              ),
              if (trailing != null) SizedBox(width: AppSpacing.w12),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Sentence-case header above a group ("Security").
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.text, {super.key, this.info, this.action});

  final String text;

  /// The group's explanation, behind an info icon right after the header; never a paragraph under the group.
  final AppInfoButton? info;

  /// A control for the whole group, such as Edit, at the header's far end.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final Widget label = Text(text, style: AppTypography.overline(context.palette));

    final Widget title = switch (info) {
      final AppInfoButton button => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(child: label),
          button,
        ],
      ),
      null => label,
    };

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
      child: switch (action) {
        final Widget control => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(child: title),
            control,
          ],
        ),
        null => title,
      },
    );
  }
}

/// Platform switch in the app's colours.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged, required this.semanticLabel});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      label: semanticLabel,
      child: Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: palette.primary, inactiveTrackColor: palette.track),
    );
  }
}

/// Options that only count while a switch above them is on: faded and not tappable while off, their values kept.
class AppDimmed extends StatelessWidget {
  const AppDimmed({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: !enabled,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : AppPalette.disabledOpacity,
          duration: AppMotion.of(context, AppMotion.fast),
          child: child,
        ),
      );
}

/// A pill that toggles on its own, for multi-select choices; the check icon marks it on.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({super.key, required this.label, required this.selected, required this.onTap, this.leading, this.fill = false});

  final String label;

  /// Takes the width it is given and centres its content in tighter padding: for equal chips across a row, where the
  /// check a picked chip gains must not change the row.
  final bool fill;

  /// Drawn before the label, such as a wallet's logo.
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? palette.accentSoft : palette.chip,
        shape: StadiumBorder(side: BorderSide(color: selected ? palette.primary : Colors.transparent)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () {
            AppMotion.selection();
            onTap();
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: fill ? AppSpacing.w8 : AppSpacing.w16),
              child: Row(
                mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (selected) ...<Widget>[AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.primary), SizedBox(width: AppSpacing.w4)],
                  if (leading case final Widget mark) ...<Widget>[mark, SizedBox(width: AppSpacing.w8)],
                  // A filled chip shrinks a label that cannot fit (large text sizes) instead of wrapping the row.
                  if (fill)
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, maxLines: 1, style: AppTypography.captionStrong(palette).copyWith(color: selected ? palette.ink : palette.muted)),
                      ),
                    )
                  else
                    Text(label, style: AppTypography.captionStrong(palette).copyWith(color: selected ? palette.ink : palette.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
