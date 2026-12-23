import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'app_presenters.dart';
import 'app_primitives.dart';

/// The order just dropped, shown until the saved one catches up so nothing jumps back; a failed save puts it back.
mixin _DroppedOrder<T, W extends StatefulWidget> on State<W> {
  List<String>? _order;

  List<T> get saved;

  String idOf(T item);

  Future<void> save(List<T> items);

  List<String> _ids(List<T> items) => items.map(idOf).toList();

  /// The items in the order on screen.
  List<T> get shown {
    final List<String>? order = _order;
    final Map<String, T> byId = <String, T>{for (final T item in saved) idOf(item): item};

    if (order == null || order.length != byId.length || !order.every(byId.containsKey)) return saved;

    return <T>[for (final String id in order) byId[id] as T];
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Nothing left to hold once the saved order is the one on screen, or an item came or went.
    if (listEquals(_ids(shown), _ids(saved))) _order = null;
  }

  Future<void> _commit(List<T> items) async {
    setState(() => _order = _ids(items));
    try {
      await save(items);
    } catch (error) {
      // Logged with its stack by the repository.
      if (!mounted) return;
      setState(() => _order = null);
      AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

/// A card's rows as a sliver, reordered by holding one: a firm haptic, the row grows, then it follows the finger
/// while the others slide out of its way. There is no edit mode; a tap stays the row's own.
class AppReorderList<T> extends StatefulWidget {
  const AppReorderList({
    super.key,
    required this.items,
    required this.idOf,
    required this.itemBuilder,
    required this.onReorder,
    this.roundTop = true,
    this.roundBottom = true,
  });

  final List<T> items;
  final String Function(T item) idOf;
  final Widget Function(T item) itemBuilder;

  /// Saves the items in their new order; it throws when that fails.
  final Future<void> Function(List<T> items) onReorder;

  /// Whether the first and last rows sit at the card's rounded edges.
  final bool roundTop;
  final bool roundBottom;

  /// How much a held row grows: about the card's gutter shared by its two sides.
  static const double liftedScale = 1.04;

  @override
  State<AppReorderList<T>> createState() => _AppReorderListState<T>();
}

class _AppReorderListState<T> extends State<AppReorderList<T>> with _DroppedOrder<T, AppReorderList<T>> {
  /// The row last held: what follows the finger stays that row even if the list changes meanwhile.
  T? _lifted;

  @override
  List<T> get saved => widget.items;

  @override
  String idOf(T item) => widget.idOf(item);

  @override
  Future<void> save(List<T> items) => widget.onReorder(items);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final List<T> items = shown;
    final Radius corner = Radius.circular(AppSpacing.r24);

    return SliverReorderableList(
      itemCount: items.length,
      onReorderStart: (int index) {
        _lifted = items[index];
        AppMotion.hold();
      },
      onReorderItem: (int from, int to) {
        if (from != to) _commit(List<T>.of(items)..removeAt(from)..insert(to, items[from]));
      },
      // The lifted row stays flat (an edge, no shadow) and leaves its divider behind.
      proxyDecorator: (Widget _, int index, Animation<double> lift) {
        return ScaleTransition(
          scale: Tween<double>(begin: 1, end: AppReorderList.liftedScale).animate(lift),
          child: Material(
            color: palette.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(corner),
              side: BorderSide(color: palette.line, width: AppSpacing.hairline),
            ),
            child: widget.itemBuilder(_lifted ?? items[index]),
          ),
        );
      },
      itemBuilder: (BuildContext context, int index) {
        return ReorderableDelayedDragStartListener(
          key: ValueKey<String>(idOf(items[index])),
          index: index,
          // One row has nowhere to go.
          enabled: items.length > 1,
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.vertical(
              top: widget.roundTop && index == 0 ? corner : Radius.zero,
              bottom: widget.roundBottom && index == items.length - 1 ? corner : Radius.zero,
            ),
            clipBehavior: Clip.antiAlias,
            // The divider takes no height, so a row measures the same lifted or not.
            child: Stack(
              children: <Widget>[
                widget.itemBuilder(items[index]),
                if (index > 0) const Positioned(top: 0, left: 0, right: 0, child: AppDivider()),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Tiles in fixed columns, reordered as [AppReorderList] rows are: hold, feel it, drag; the other tiles slide.
class AppReorderGrid<T> extends StatefulWidget {
  const AppReorderGrid({
    super.key,
    required this.items,
    required this.idOf,
    required this.itemBuilder,
    required this.onReorder,
    required this.columns,
    required this.tileExtent,
    required this.mainGap,
    required this.crossGap,
  });

  final List<T> items;
  final String Function(T item) idOf;
  final Widget Function(T item) itemBuilder;

  /// Saves the items in their new order; it throws when that fails.
  final Future<void> Function(List<T> items) onReorder;

  final int columns;

  /// A tile's height, the same for all.
  final double tileExtent;
  final double mainGap;
  final double crossGap;

  /// How much a held tile grows; more than a row, as it is far smaller.
  static const double liftedScale = 1.15;

  @override
  State<AppReorderGrid<T>> createState() => _AppReorderGridState<T>();
}

class _AppReorderGridState<T> extends State<AppReorderGrid<T>> with _DroppedOrder<T, AppReorderGrid<T>> {
  /// The tile under the finger, its top-left corner, and where the finger holds it.
  String? _lifted;
  Offset _at = Offset.zero;
  Offset _grip = Offset.zero;

  /// The last tile lifted, drawn above the others until it has settled in its place.
  String? _top;

  @override
  List<T> get saved => widget.items;

  @override
  String idOf(T item) => widget.idOf(item);

  @override
  Future<void> save(List<T> items) => widget.onReorder(items);

  @override
  void didUpdateWidget(AppReorderGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ids(saved).contains(_lifted)) _lifted = null;
  }

  double _columnStep(double width) => (width + widget.crossGap) / widget.columns;

  double get _rowStep => widget.tileExtent + widget.mainGap;

  Offset _slot(int index, double width) => Offset(index % widget.columns * _columnStep(width), index ~/ widget.columns * _rowStep);

  RenderBox get _box => context.findRenderObject()! as RenderBox;

  Drag? _lift(String id, Offset global) {
    // A second finger lifts nothing while a tile is up.
    if (_lifted != null) return null;
    final RenderBox box = _box;
    final Offset slot = _slot(_ids(shown).indexOf(id), box.size.width);

    AppMotion.hold();
    setState(() {
      _lifted = _top = id;
      _at = slot;
      _grip = box.globalToLocal(global) - slot;
    });

    return _TileDrag(onMove: _move, onDrop: _drop, onCancel: _cancel);
  }

  /// Follows the finger; the tile takes the place its centre is over and the tiles between shift by one.
  void _move(Offset global) {
    final String? lifted = _lifted;

    if (!mounted || lifted == null) return;
    final RenderBox box = _box;
    final Offset at = box.globalToLocal(global) - _grip;
    final List<String> order = _ids(shown);
    final int column = (at.dx / _columnStep(box.size.width)).round().clamp(0, widget.columns - 1);
    final int row = (at.dy / _rowStep).round().clamp(0, (order.length - 1) ~/ widget.columns);
    final int to = (row * widget.columns + column).clamp(0, order.length - 1);

    setState(() {
      _at = at;
      _order = order
        ..remove(lifted)
        ..insert(to, lifted);
    });
  }

  void _drop() {
    if (!mounted || _lifted == null) return;
    final List<T> items = shown;

    setState(() => _lifted = null);
    if (!listEquals(_ids(items), _ids(saved))) _commit(items);
  }

  void _cancel() {
    if (!mounted) return;
    setState(() {
      _lifted = null;
      _order = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<T> items = shown;
    final int rows = (items.length / widget.columns).ceil();
    final List<(int, T)> tiles = items.indexed.toList();
    final int top = tiles.indexWhere(((int, T) tile) => idOf(tile.$2) == _top);

    if (top >= 0) tiles.add(tiles.removeAt(top));

    return SizedBox(
      height: rows == 0 ? 0 : rows * _rowStep - widget.mainGap,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              for (final (int index, T item) in tiles) _tile(context, item, _slot(index, box.maxWidth), _columnStep(box.maxWidth) - widget.crossGap),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, T item, Offset slot, double width) {
    final String id = idOf(item);
    final bool lifted = id == _lifted;
    final Offset at = lifted ? _at : slot;

    return AnimatedPositioned(
      key: ValueKey<String>(id),
      // Under the finger it keeps up with it; every other move is a slide.
      duration: lifted ? Duration.zero : AppMotion.of(context, AppMotion.base),
      curve: AppMotion.enter,
      left: at.dx,
      top: at.dy,
      width: width,
      height: widget.tileExtent,
      child: RawGestureDetector(
        gestures: <Type, GestureRecognizerFactory>{
          DelayedMultiDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<DelayedMultiDragGestureRecognizer>(
            DelayedMultiDragGestureRecognizer.new,
            (DelayedMultiDragGestureRecognizer hold) => hold.onStart = (Offset global) => _lift(id, global),
          ),
        },
        child: AnimatedScale(
          scale: lifted ? AppReorderGrid.liftedScale : 1,
          duration: AppMotion.of(context, AppMotion.fast),
          child: widget.itemBuilder(item),
        ),
      ),
    );
  }
}

/// One held tile's finger, reported to the grid.
class _TileDrag extends Drag {
  _TileDrag({required this.onMove, required this.onDrop, required this.onCancel});

  final ValueChanged<Offset> onMove;
  final VoidCallback onDrop;
  final VoidCallback onCancel;

  @override
  void update(DragUpdateDetails details) => onMove(details.globalPosition);

  @override
  void end(DragEndDetails details) => onDrop();

  @override
  void cancel() => onCancel();
}
