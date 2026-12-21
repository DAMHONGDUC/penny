import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import 'app_glass.dart';
import 'app_info_sheet.dart';
import 'app_primitives.dart';

/// One option of an [AppSegmented]: a short label, no icon, so every segmented control reads the same.
final class AppSegment<T> {
  const AppSegment(this.value, this.label);

  final T value;
  final String label;
}

/// The one segmented control: the same track, pill size, text and feedback everywhere.
/// Tap a segment or slide along the track; the thumb follows the finger and settles on release, like a switch.
class AppSegmented<T> extends StatefulWidget {
  const AppSegmented({super.key, required this.segments, required this.selected, required this.onChanged, this.shrinkWrap = false});

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// As wide as its labels, for a control in a header or at the end of a row; otherwise the segments share the full width.
  final bool shrinkWrap;

  @override
  State<AppSegmented<T>> createState() => _AppSegmentedState<T>();
}

class _AppSegmentedState<T> extends State<AppSegmented<T>> {
  /// The box the thumb and the labels share; every rect below is in its coordinates.
  final GlobalKey _stackKey = GlobalKey();

  /// One key per pill, to measure each one: shrink-wrapped pills are as wide as their labels.
  List<GlobalKey> _keys = <GlobalKey>[];

  /// Each pill's rect, measured after layout; null until the first frame, when the selected pill paints its own background.
  List<Rect>? _rects;

  /// Where the finger is along the track while it drags, else null and the thumb sits on the selected segment.
  double? _dragX;

  /// The last value this drag picked, so a finger resting on one segment fires it once.
  T? _dragged;

  List<GlobalKey> get _pillKeys {
    if (_keys.length != widget.segments.length) {
      _keys = List<GlobalKey>.generate(widget.segments.length, (_) => GlobalKey());
      _rects = null;
    }
    return _keys;
  }

  /// Reads the pills' rects after layout, and rebuilds only when one moved (a label changed, the width changed).
  void _measure() {
    if (!mounted) return;
    final RenderObject? stack = _stackKey.currentContext?.findRenderObject();
    if (stack is! RenderBox || !stack.hasSize) return;
    final List<Rect> rects = <Rect>[];
    for (final GlobalKey key in _keys) {
      final RenderObject? pill = key.currentContext?.findRenderObject();
      if (pill is! RenderBox || !pill.hasSize) return;
      rects.add(pill.localToGlobal(Offset.zero, ancestor: stack) & pill.size);
    }
    final List<Rect>? old = _rects;
    if (old != null && old.length == rects.length && <int>[for (int i = 0; i < rects.length; i++) i].every((int i) => old[i] == rects[i])) return;
    setState(() => _rects = rects);
  }

  void _dragTo(Offset global) {
    final RenderObject? stack = _stackKey.currentContext?.findRenderObject();
    final List<Rect>? rects = _rects;
    if (stack is! RenderBox || rects == null || rects.isEmpty) return;
    final double x = stack.globalToLocal(global).dx.clamp(rects.first.left, rects.last.right);
    setState(() => _dragX = x);

    final int index = rects.indexWhere((Rect rect) => x >= rect.left && x <= rect.right);
    if (index < 0) return;
    final T value = widget.segments[index].value;
    if (value == (_dragged ?? widget.selected)) return;
    _dragged = value;
    AppMotion.selection();
    widget.onChanged(value);
  }

  void _release() {
    if (_dragX == null) return;
    setState(() {
      _dragX = null;
      _dragged = null;
    });
  }

  /// The thumb: on the selected pill at rest; while dragging, centred on the finger, its width eased between the two
  /// pills the finger is between, and kept inside the track.
  Rect _thumb(List<Rect> rects) {
    final int selected = widget.segments.indexWhere((AppSegment<T> segment) => segment.value == widget.selected);
    final Rect home = rects[selected < 0 ? 0 : selected];
    final double? x = _dragX;
    if (x == null) return home;

    double width = rects.first.width;
    for (int i = 0; i < rects.length; i++) {
      if (x <= rects[i].center.dx) {
        if (i == 0) {
          width = rects[0].width;
        } else {
          final double t = (x - rects[i - 1].center.dx) / (rects[i].center.dx - rects[i - 1].center.dx);
          width = lerpDouble(rects[i - 1].width, rects[i].width, t) ?? rects[i].width;
        }
        break;
      }
      width = rects[i].width;
    }
    final double left = (x - width / 2).clamp(rects.first.left, rects.last.right - width);
    return Rect.fromLTWH(left, home.top, width, home.height);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.rPill);
    final List<GlobalKey> keys = _pillKeys;
    final List<Rect>? rects = _rects;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());

    // Every pill at one width and every label at one size; full width splits evenly, shrink-wrapped fits the widest label.
    // Only a control too narrow for its widest label shrinks the labels, all by one factor.
    final Widget labels = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final TextStyle style = AppTypography.bodyStrong(palette);
        final TextScaler scaler = MediaQuery.textScalerOf(context);
        final double inset = AppSpacing.w8 * 2;
        final List<double> textWidths = <double>[
          for (final AppSegment<T> segment in widget.segments)
            (TextPainter(text: TextSpan(text: segment.label, style: style), textDirection: Directionality.of(context), textScaler: scaler, maxLines: 1)..layout()).width,
        ];
        final int count = textWidths.length;
        final double widest = textWidths.fold<double>(0, math.max);
        final double available = constraints.maxWidth;
        final double scale = available.isFinite && (widest + inset) * count > available ? ((available / count - inset) / widest).clamp(0.5, 1) : 1;
        final double natural = widest * scale + inset;
        // Never wider than the track: a full-width control always splits it evenly.
        final double pill = !available.isFinite ? natural : (widget.shrinkWrap ? math.min(natural, available / count) : available / count);

        return Row(
          mainAxisSize: widget.shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
          children: <Widget>[
            for (final (int index, AppSegment<T> segment) in widget.segments.indexed)
              _SegmentPill<T>(
                key: keys[index],
                segment: segment,
                selected: segment.value == widget.selected,
                paintBackground: rects == null,
                width: pill,
                fontScale: scale,
                onTap: () => widget.onChanged(segment.value),
              ),
          ],
        );
      },
    );

    final Widget track = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (DragStartDetails details) {
        _dragged = null;
        _dragTo(details.globalPosition);
      },
      onHorizontalDragUpdate: (DragUpdateDetails details) => _dragTo(details.globalPosition),
      onHorizontalDragEnd: (_) => _release(),
      onHorizontalDragCancel: _release,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w4),
        child: Stack(
          key: _stackKey,
          children: <Widget>[
            if (rects != null && rects.length == widget.segments.length)
              Builder(
                builder: (BuildContext context) {
                  final Rect thumb = _thumb(rects);
                  return AnimatedPositioned.fromRect(
                    // Glued to the finger while it drags, a short settle once it lets go or a tap moves it.
                    duration: _dragX == null ? AppMotion.of(context, AppMotion.fast) : Duration.zero,
                    curve: AppMotion.enter,
                    rect: thumb,
                    child: DecoratedBox(decoration: BoxDecoration(color: palette.segmentOn, borderRadius: radius)),
                  );
                },
              ),
            labels,
          ],
        ),
      ),
    );

    if (context.look.glass) return AppGlass(borderRadius: radius, tint: palette.glassTrack, child: track);

    return DecoratedBox(decoration: BoxDecoration(color: palette.segment, borderRadius: radius), child: track);
  }
}

class _SegmentPill<T> extends StatelessWidget {
  const _SegmentPill({
    super.key,
    required this.segment,
    required this.selected,
    required this.paintBackground,
    required this.width,
    required this.fontScale,
    required this.onTap,
  });

  final AppSegment<T> segment;
  final bool selected;

  /// Only before the thumb is measured: the selected pill paints the thumb's colour itself for that first frame.
  final bool paintBackground;

  /// Worked out by the control for all its pills at once, so they share one text size.
  final double width;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextStyle base = AppTypography.bodyStrong(palette);

    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppMotion.selection();
          onTap();
        },
        child: Container(
          width: width,
          height: AppSpacing.segmentHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected && paintBackground ? palette.segmentOn : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.rPill),
          ),
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.of(context, AppMotion.fast),
            style: base.copyWith(color: selected ? palette.ink : palette.muted, fontSize: (base.fontSize ?? 14) * fontScale),
            child: Text(segment.label, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
          ),
        ),
      ),
    );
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
