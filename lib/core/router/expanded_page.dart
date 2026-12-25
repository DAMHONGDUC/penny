import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_palette.dart';

/// The page a sheet turned into: it fades in where the sheet stands, and leaves like any page.
class ExpandedPage extends Page<void> {
  const ExpandedPage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _ExpandedRoute(this);
}

class _ExpandedRoute extends PageRoute<void> with MaterialRouteTransitionMixin<void> {
  _ExpandedRoute(ExpandedPage page) : super(settings: page);

  /// Both follow the route only once it has arrived, so entering it fades without sliding.
  final ProxyAnimation _fade = ProxyAnimation(kAlwaysDismissedAnimation);
  final ProxyAnimation _move = ProxyAnimation(kAlwaysCompleteAnimation);

  @override
  Widget buildContent(BuildContext context) => ColoredBox(color: context.palette.background, child: (settings as ExpandedPage).child);

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => AppMotion.of(navigator!.context, AppMotion.base);

  @override
  void install() {
    super.install();
    _fade.parent = animation;
    animation!.addStatusListener(_arrived);
  }

  void _arrived(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    animation!.removeStatusListener(_arrived);
    _fade.parent = kAlwaysCompleteAnimation;
    _move.parent = animation;
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    return FadeTransition(opacity: _fade, child: super.buildTransitions(context, _move, secondaryAnimation, child));
  }
}
