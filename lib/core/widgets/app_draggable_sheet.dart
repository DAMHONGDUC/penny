import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'app_presenters.dart';
import 'app_primitives.dart';

/// A sheet in the page's colour that follows the finger: at the top it calls [onExpand] to become a page, dragged
/// down it closes. A scroll view inside with `primary: true` scrolls first, then moves the sheet.
class AppDraggableSheet extends StatefulWidget {
  const AppDraggableSheet({super.key, required this.child, required this.onExpand});

  final Widget child;

  /// Opens the page that takes the sheet's place; the sheet removes itself once that page is up.
  final VoidCallback onExpand;

  @override
  State<AppDraggableSheet> createState() => _AppDraggableSheetState();
}

extension AppDraggableSheetPresenter on AppDraggableSheet {
  Future<T?> show<T>(BuildContext context) {
    final Duration duration = AppMotion.of(context, AppMotion.base);

    FocusManager.instance.primaryFocus?.unfocus();

    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      // The sheet moves itself.
      enableDrag: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      sheetAnimationStyle: AnimationStyle(duration: duration, reverseDuration: duration),
      builder: (BuildContext _) => this,
    );
  }
}

class _AppDraggableSheetState extends State<AppDraggableSheet> with SingleTickerProviderStateMixin {
  /// A release this far down, as a share of the sheet, or this fast, closes it.
  static const double _closeShare = 0.25;
  static const double _closeVelocity = 700;

  late final AnimationController _settle = AnimationController(vsync: this, duration: AppMotion.base)..addListener(_settling);
  late final _SheetScrollController _scroll = _SheetScrollController(this);

  /// How far the finger has taken the sheet from rest, up being positive.
  double _moved = 0;
  double _releasedAt = 0;

  /// The height as the drag began; null at rest.
  double? _rest;

  /// The way left to the top as the drag began.
  double _travel = 0;
  bool _expanded = false;

  /// Where the fields were scrolled to as the sheet left its rest.
  double? scrolled;

  bool get moved => _moved != 0;

  @override
  void dispose() {
    _settle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// False while the keyboard is up: the drag puts it away first, so the sheet is measured at its own height.
  bool _begin() {
    _settle.stop();
    if (_rest != null) return true;
    if (View.of(context).viewInsets.bottom > 0) {
      FocusManager.instance.primaryFocus?.unfocus();

      return false;
    }
    final double rest = context.size!.height;
    final double top = MediaQueryData.fromView(View.of(context)).viewPadding.top;

    _rest = rest;
    // A sheet already near the top still takes a real drag.
    _travel = math.max(MediaQuery.sizeOf(context).height - top - rest, AppSpacing.h56);
    FocusManager.instance.primaryFocus?.unfocus();

    return true;
  }

  void drag(double up) {
    if (_expanded || !_begin()) return;
    if (_moved == 0 && _scroll.hasClients) scrolled ??= _scroll.position.pixels;
    final double next = _moved + up;

    // Stops at rest on the way back, so the scroll view inside can take over again.
    setState(() => _moved = _moved * next < 0 ? 0 : math.min(next, _travel));
    if (_moved >= _travel) unawaited(_expand());
  }

  /// [down] is the finger's speed at the release.
  void release(double down) {
    final double? rest = _rest;

    if (_expanded || rest == null) return;
    if (_moved < 0 && (-_moved > rest * _closeShare || down > _closeVelocity)) {
      Navigator.of(context).pop();

      return;
    }
    _releasedAt = _moved;
    if (AppMotion.reduced(context) || _moved == 0) return _atRest();
    unawaited(_settle.forward(from: 0));
  }

  void _settling() {
    setState(() => _moved = _releasedAt * (1 - AppMotion.enter.transform(_settle.value)));
    if (_settle.value == 1) _atRest();
  }

  void _atRest() {
    setState(() {
      _moved = 0;
      _rest = null;
    });
    // Let go only after the layout at rest has put the fields back.
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (_rest == null) scrolled = null;
    });
  }

  Future<void> _expand() async {
    final ModalRoute<Object?> sheet = ModalRoute.of(context)!;
    final NavigatorState navigator = Navigator.of(context);

    final Duration covering = AppMotion.of(context, AppMotion.base);

    _expanded = true;
    unawaited(AppMotion.success());
    widget.onExpand();
    // Removed only once the page has faded in over it, so no frame is left blank.
    while (mounted && sheet.isCurrent) {
      await WidgetsBinding.instance.endOfFrame;
    }
    await Future<void>.delayed(covering);
    if (sheet.isActive) navigator.removeRoute(sheet);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final double screen = MediaQuery.sizeOf(context).height;
    final double? rest = _rest;
    final bool raised = rest != null && _moved > 0;
    // Null is as tall as the content.
    final double? height = raised ? rest + _moved : null;
    // The corners square off with the finger, so they are flat by the time the sheet is a page.
    final double corner = raised ? AppSpacing.r24 * (1 - _moved / _travel) : AppSpacing.r24;

    return Transform.translate(
      offset: Offset(0, math.max(0, -_moved)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (DragStartDetails _) => _begin(),
        onVerticalDragUpdate: (DragUpdateDetails details) => drag(-details.delta.dy),
        onVerticalDragEnd: (DragEndDetails details) => release(details.velocity.pixelsPerSecond.dy),
        onVerticalDragCancel: () => release(0),
        child: Material(
          color: palette.background,
          clipBehavior: Clip.antiAlias,
          // The shape follows the finger; Material would otherwise trail behind it.
          animationDuration: Duration.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(corner))),
          child: SizedBox(
            height: height,
            child: _content(context, palette, maxHeight: height == null ? screen * AppSheet.maxHeightFactor : double.infinity),
          ),
        ),
      ),
    );
  }

  /// Laid out as the kit's sheet: a grabber, a close button level with the title, the keyboard under it all.
  Widget _content(BuildContext context, AppPalette palette, {required double maxHeight}) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Stack(
            fit: StackFit.passthrough,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h24, AppSpacing.gutter, AppSpacing.bottomGap(context)),
                // Only a view that asks for it: a grid inside keeps its own.
                child: PrimaryScrollController(controller: _scroll, automaticallyInheritForPlatforms: const <TargetPlatform>{}, child: widget.child),
              ),
              Positioned(
                top: AppSpacing.h8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: AppSpacing.sheetGrabberWidth,
                    height: AppSpacing.h4,
                    decoration: BoxDecoration(color: palette.line, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.h12,
                right: AppSpacing.w8,
                child: IconButton(
                  tooltip: AppLocalizations.of(context).commonClose,
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: AppIcon(AppIcons.close, color: palette.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetScrollController extends ScrollController {
  _SheetScrollController(this.sheet);

  final _AppDraggableSheetState sheet;

  @override
  ScrollPosition createScrollPosition(ScrollPhysics physics, ScrollContext context, ScrollPosition? oldPosition) =>
      _SheetScrollPosition(sheet: sheet, physics: physics, context: context, oldPosition: oldPosition);
}

/// Scrolls until it reaches an edge, then the same finger moves the sheet.
class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({required this.sheet, required super.physics, required super.context, super.oldPosition});

  final _AppDraggableSheetState sheet;

  @override
  void applyUserOffset(double delta) {
    // A positive delta is the finger going down, towards the top of the list.
    final bool atEdge = delta > 0 ? pixels <= minScrollExtent : pixels >= maxScrollExtent;

    if (!sheet.moved && !atEdge) {
      sheet.scrolled = null;

      return super.applyUserOffset(delta);
    }
    sheet.drag(-delta);
  }

  /// A taller sheet leaves less to scroll, which would lose the place; it is held until the sheet rests.
  @override
  bool applyContentDimensions(double minScrollExtent, double maxScrollExtent) {
    final double? held = sheet.scrolled;

    if (held != null) correctPixels(clampDouble(held, minScrollExtent, maxScrollExtent));

    return super.applyContentDimensions(minScrollExtent, maxScrollExtent);
  }

  @override
  void goBallistic(double velocity) {
    // Also called when the sizes change; only the end of a drag releases the sheet.
    if (activity is! DragScrollActivity) return super.goBallistic(velocity);
    final bool moved = sheet.moved;

    sheet.release(-velocity);
    super.goBallistic(moved ? 0 : velocity);
  }
}
