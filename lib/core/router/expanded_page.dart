import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_motion.dart';
import '../theme/app_palette.dart';

/// The page a sheet turned into: it stands where the sheet stood at once, its content fading in, and leaves like any page.
class ExpandedPage extends Page<void> {
  const ExpandedPage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _ExpandedRoute(this);
}

class _ExpandedRoute extends PageRoute<void> with MaterialRouteTransitionMixin<void> {
  _ExpandedRoute(ExpandedPage page) : super(settings: page);

  @override
  Widget buildContent(BuildContext context) => _FadeIn(child: (settings as ExpandedPage).child);

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => Duration.zero;
}

/// The content over the page's own colour, so no other page shows through while it appears.
class _FadeIn extends StatefulWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this, duration: AppMotion.base);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _fade.value = 1;
    } else if (!_fade.isCompleted) {
      unawaited(_fade.forward());
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.background,
      child: FadeTransition(opacity: _fade, child: widget.child),
    );
  }
}
