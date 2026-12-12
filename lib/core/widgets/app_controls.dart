import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_glass.dart';
import 'app_primitives.dart';

/// One option of an [AppSegmented].
final class AppSegment<T> {
  const AppSegment(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Pill segmented control (Chi / Thu, theme mode).
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({super.key, required this.segments, required this.selected, required this.onChanged, this.compact = false, this.stacked = false});

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Small text, for a control that sits at the end of a row.
  final bool compact;

  /// Icon above a small label in rounded tiles, for the chart picker (07).
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius radius = BorderRadius.circular(stacked ? AppSpacing.r16 : AppSpacing.rPill);
    final Widget track = Padding(
        padding: EdgeInsets.all(AppSpacing.w4),
        child: Row(
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: <Widget>[
            for (final AppSegment<T> segment in segments)
              _SegmentPill<T>(
                segment: segment,
                selected: segment.value == selected,
                compact: compact,
                stacked: stacked,
                onTap: () => onChanged(segment.value),
              ),
          ],
        ),
      );

    if (context.look.glass) return AppGlass(borderRadius: radius, tint: palette.glassTrack, shadow: false, child: track);

    return DecoratedBox(decoration: BoxDecoration(color: palette.segment, borderRadius: radius), child: track);
  }
}

class _SegmentPill<T> extends StatelessWidget {
  const _SegmentPill({required this.segment, required this.selected, required this.compact, required this.stacked, required this.onTap});

  final AppSegment<T> segment;
  final bool selected;
  final bool compact;
  final bool stacked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextStyle base = compact || stacked ? AppTypography.captionStrong(palette) : AppTypography.bodyStrong(palette);
    final Color foreground = selected ? palette.ink : palette.muted;
    final Widget pill = Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppMotion.selection();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          curve: AppMotion.enter,
          height: stacked ? AppSpacing.h56 : (compact ? AppSpacing.h32 : AppSpacing.touchTarget - AppSpacing.h8),
          padding: EdgeInsets.symmetric(horizontal: stacked ? AppSpacing.w4 : (compact && segment.icon != null ? AppSpacing.w8 : AppSpacing.w12)),
          decoration: BoxDecoration(
            color: selected ? palette.segmentOn : Colors.transparent,
            borderRadius: BorderRadius.circular(stacked ? AppSpacing.r12 : AppSpacing.rPill),
            boxShadow: selected && stacked ? <BoxShadow>[BoxShadow(color: palette.shadow, blurRadius: AppSpacing.r4, offset: Offset(0, AppSpacing.h2 / 2))] : null,
          ),
          child: stacked
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (segment.icon != null) AppIcon(segment.icon!, size: AppIconSize.small, color: foreground),
                    SizedBox(height: AppSpacing.h4),
                    Text(segment.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: base.copyWith(color: foreground)),
                  ],
                )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (segment.icon != null) AppIcon(segment.icon!, size: AppIconSize.small, color: foreground),
              if (segment.icon != null) SizedBox(width: AppSpacing.w4),
              Flexible(child: Text(segment.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: base.copyWith(color: foreground))),
            ],
          ),
        ),
      ),
    );

    return compact ? pill : Expanded(child: pill);
  }
}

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

    return InkWell(
      onTap: onTap,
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

/// Small caps header above a group ("BẢO MẬT").
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
        child: Text(text, style: AppTypography.overline(context.palette)),
      );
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

/// A pill that toggles on its own, for multi-select choices; the check icon marks it on.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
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
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected) ...<Widget>[AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.primary), SizedBox(width: AppSpacing.w4)],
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
