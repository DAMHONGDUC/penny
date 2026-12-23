import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/gestures.dart';

/// The iOS page slide, with the back swipe taken from anywhere on the page: Flutter's own only starts in the 20 pt at the edge.
class SwipeBackPageTransitionsBuilder extends CupertinoPageTransitionsBuilder {
  const SwipeBackPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return super.buildTransitions<T>(route, context, animation, secondaryAnimation, _SwipeBackArea(route: route, child: child));
  }
}

/// Wraps the page rather than covering it, so a switch, slider or chip row under the finger claims the drag first.
class _SwipeBackArea extends StatefulWidget {
  const _SwipeBackArea({required this.route, required this.child});

  final PageRoute<Object?> route;
  final Widget child;

  @override
  State<_SwipeBackArea> createState() => _SwipeBackAreaState();
}

class _SwipeBackAreaState extends State<_SwipeBackArea> {
  /// Set while a finger holds the page.
  _SwipeBackDrag? _drag;

  @override
  void dispose() {
    final _SwipeBackDrag? drag = _drag;

    // The navigator cannot be told while the tree is being torn down.
    if (drag != null) WidgetsBinding.instance.addPostFrameCallback((Duration _) => drag.abandon());
    super.dispose();
  }

  void _start(DragStartDetails _) => _drag = _SwipeBackDrag(widget.route);

  void _update(DragUpdateDetails details) => _drag?.move(details.delta.dx / context.size!.width);

  void _end(DragEndDetails details) => _release(details.velocity.pixelsPerSecond.dx / context.size!.width);

  void _release(double velocity) {
    _drag?.release(velocity);
    _drag = null;
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory>{
        _RightwardDragRecognizer: GestureRecognizerFactoryWithHandlers<_RightwardDragRecognizer>(
          () => _RightwardDragRecognizer(debugOwner: this),
          (_RightwardDragRecognizer recognizer) => recognizer
            ..enabled = (() => widget.route.popGestureEnabled)
            ..onStart = _start
            ..onUpdate = _update
            ..onEnd = _end
            ..onCancel = () => _release(0),
        ),
      },
      child: widget.child,
    );
  }
}

/// Claims a drag only once it has moved right, and only while the page can be popped.
class _RightwardDragRecognizer extends HorizontalDragGestureRecognizer {
  _RightwardDragRecognizer({super.debugOwner}) {
    // Alone under the finger it would otherwise win at once, whichever way the finger goes.
    onlyAcceptDragOnThreshold = true;
  }

  late ValueGetter<bool> enabled;

  @override
  bool isPointerAllowed(PointerEvent event) => enabled() && super.isPointerAllowed(event);

  @override
  bool hasSufficientGlobalDistanceToAccept(PointerDeviceKind pointerDeviceKind, double? deviceTouchSlop) {
    return globalDistanceMoved > computeHitSlop(pointerDeviceKind, gestureSettings);
  }
}

/// One drag of the page, settled the way Flutter's edge swipe settles so both feel the same.
final class _SwipeBackDrag {
  _SwipeBackDrag(this._route)
    : _navigator = _route.navigator!,
      // ignore: invalid_use_of_protected_member, the route offers no public way to follow a finger.
      _controller = _route.controller! {
    _navigator.didStartUserGesture();
  }

  /// Page widths per second.
  static const double _minFling = 1;
  static const Duration _settle = Duration(milliseconds: 350);
  static const Curve _curve = Curves.fastEaseInToSlowEaseOut;

  final PageRoute<Object?> _route;
  final NavigatorState _navigator;
  final AnimationController _controller;

  /// 1 is the page fully on screen, 0 fully off it.
  void move(double delta) => _controller.value -= delta;

  void release(double velocity) {
    final bool current = _route.isCurrent;

    if (_stays(velocity)) {
      _controller.animateTo(1, duration: _settle, curve: _curve);
    } else {
      if (current) _navigator.pop();
      // The pop may already have finished when the page was fully off.
      if (_controller.isAnimating) _controller.animateBack(0, duration: _settle, curve: _curve);
    }

    if (!_controller.isAnimating) {
      _navigator.didStopUserGesture();
      return;
    }

    // The slide stays linear until it lands, or it would jump to the eased curve midway.
    late final AnimationStatusListener onStatus;
    onStatus = (AnimationStatus _) {
      _navigator.didStopUserGesture();
      _controller.removeStatusListener(onStatus);
    };
    _controller.addStatusListener(onStatus);
  }

  void abandon() {
    if (_navigator.mounted) _navigator.didStopUserGesture();
  }

  bool _stays(double velocity) {
    // Something else navigated mid-drag: the page goes where that left it.
    if (!_route.isCurrent) return _route.isActive;
    if (velocity.abs() >= _minFling) return velocity <= 0;

    return _controller.value > 0.5;
  }
}
