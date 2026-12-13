import 'dart:ui' show lerpDouble;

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
/// Tap a segment, or slide a finger along the track: the white thumb follows the finger, the segment under it is picked
/// as it passes, and on release the thumb settles on that segment — like a switch.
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

    final Widget labels = Row(
      mainAxisSize: widget.shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      children: <Widget>[
        for (final (int index, AppSegment<T> segment) in widget.segments.indexed)
          _SegmentPill<T>(
            key: keys[index],
            segment: segment,
            selected: segment.value == widget.selected,
            paintBackground: rects == null,
            shrinkWrap: widget.shrinkWrap,
            onTap: () => widget.onChanged(segment.value),
          ),
      ],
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

    if (context.look.glass) return AppGlass(borderRadius: radius, tint: palette.glassTrack, shadow: GlassShadow.none, child: track);

    return DecoratedBox(decoration: BoxDecoration(color: palette.segment, borderRadius: radius), child: track);
  }
}

class _SegmentPill<T> extends StatelessWidget {
  const _SegmentPill({
    super.key,
    required this.segment,
    required this.selected,
    required this.paintBackground,
    required this.shrinkWrap,
    required this.onTap,
  });

  final AppSegment<T> segment;
  final bool selected;

  /// Only before the thumb is measured: the selected pill paints the thumb's colour itself for that first frame.
  final bool paintBackground;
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
        child: Container(
          height: AppSpacing.segmentHeight,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected && paintBackground ? palette.segmentOn : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.rPill),
          ),
          // A label longer than its share shrinks a little rather than being cut off.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.of(context, AppMotion.fast),
              style: AppTypography.bodyStrong(palette).copyWith(color: selected ? palette.ink : palette.muted),
              child: Text(segment.label, maxLines: 1),
            ),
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
