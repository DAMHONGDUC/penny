import 'package:flutter/foundation.dart' show listEquals;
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
      proxyDecorator: (Widget _, int index, Animation<double> lift) => ScaleTransition(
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
      ),
      itemBuilder: (BuildContext context, int index) => ReorderableDelayedDragStartListener(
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
      ),
    );
  }
}
