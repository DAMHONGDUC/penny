import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_glass.dart';
import 'app_primitives.dart';

/// One option of an [AppSegmented]: a short label, no icon, so every segmented control reads the same.
final class AppSegment<T> {
  const AppSegment(this.value, this.label);

  final T value;
  final String label;
}

/// The one segmented control (Chi / Thu, chart picker, theme mode): the same track, pill size, text and feedback everywhere.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({super.key, required this.segments, required this.selected, required this.onChanged, this.shrinkWrap = false});

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// As wide as its labels, for a control in a header or at the end of a row; otherwise the segments share the full width.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.rPill);
    final Widget track = Padding(
      padding: EdgeInsets.all(AppSpacing.w4),
      child: Row(
        mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
        children: <Widget>[
          for (final AppSegment<T> segment in segments)
            _SegmentPill<T>(segment: segment, selected: segment.value == selected, shrinkWrap: shrinkWrap, onTap: () => onChanged(segment.value)),
        ],
      ),
    );

    if (context.look.glass) return AppGlass(borderRadius: radius, tint: palette.glassTrack, shadow: GlassShadow.none, child: track);

    return DecoratedBox(decoration: BoxDecoration(color: palette.segment, borderRadius: radius), child: track);
  }
}

class _SegmentPill<T> extends StatelessWidget {
  const _SegmentPill({required this.segment, required this.selected, required this.shrinkWrap, required this.onTap});

  final AppSegment<T> segment;
  final bool selected;
  final bool shrinkWrap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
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
          height: AppSpacing.segmentHeight,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: selected ? palette.segmentOn : Colors.transparent, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
          // A label longer than its share shrinks a little rather than being cut off.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(segment.label, maxLines: 1, style: AppTypography.bodyStrong(palette).copyWith(color: selected ? palette.ink : palette.muted)),
          ),
        ),
      ),
    );

    return shrinkWrap ? pill : Expanded(child: pill);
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
