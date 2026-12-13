import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Bottom actions: a screen's buttons pinned under its scrolling body, never inside it (owner's rule).
/// It ends [AppSpacing.bottomEdge] above the safe area. Buttons in a row share the width; rows and buttons sit [AppSpacing.actionGap] apart.
/// Use as the last child of a `Column` whose body is `Expanded`. On a screen it stays behind an open keyboard and the body takes
/// the space (owner's rule); inside a sheet ([inset] off) it rises with the keyboard.
class AppBottomActions extends StatelessWidget {
  const AppBottomActions({super.key, required this.actions, this.above = const <Widget>[], this.footer, this.inset = true});

  /// The main row, primary action last.
  final List<Widget> actions;

  /// An optional row over the main one, for a second group of actions.
  final List<Widget> above;

  /// A caption under the buttons, such as where an exported file can go.
  final String? footer;

  /// Off inside a sheet, which already pads its sides and bottom.
  final bool inset;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final String? note = footer;

    final Widget bar = SafeArea(
      top: false,
      child: Padding(
        padding: inset ? EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.bottomEdge) : EdgeInsets.only(top: AppSpacing.h16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (above.isNotEmpty) ...<Widget>[_ActionRow(children: above), SizedBox(height: AppSpacing.actionGap)],
            _ActionRow(children: actions),
            if (note != null) ...<Widget>[
              SizedBox(height: AppSpacing.h8),
              Text(note, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
            ],
          ],
        ),
      ),
    );

    return inset ? _BehindKeyboard(child: bar) : bar;
  }
}

/// Keeps a screen's actions where they sit with the keyboard closed. The Scaffold lifts the page for the keyboard and takes the
/// inset out of the body's MediaQuery, so the keyboard is read from the view, and rebuilt on every metrics change.
class _BehindKeyboard extends StatefulWidget {
  const _BehindKeyboard({required this.child});

  final Widget child;

  @override
  State<_BehindKeyboard> createState() => _BehindKeyboardState();
}

class _BehindKeyboardState extends State<_BehindKeyboard> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => setState(() {});

  @override
  Widget build(BuildContext context) {
    // How far the page was lifted: the view's inset, less what the Scaffold left in the body's MediaQuery.
    final double lifted = MediaQueryData.fromView(View.of(context)).viewInsets.bottom - MediaQuery.viewInsetsOf(context).bottom;

    return _GiveBack(keyboard: math.max(0, lifted), child: widget.child);
  }
}

/// Gives back [keyboard] of the bar's height, clipping its bottom: the body above grows into the space, as it would over a bar
/// left behind the keyboard.
class _GiveBack extends SingleChildRenderObjectWidget {
  const _GiveBack({required this.keyboard, required super.child});

  final double keyboard;

  @override
  _RenderGiveBack createRenderObject(BuildContext context) => _RenderGiveBack(keyboard);

  @override
  void updateRenderObject(BuildContext context, _RenderGiveBack renderObject) => renderObject.keyboard = keyboard;
}

class _RenderGiveBack extends RenderProxyBox {
  _RenderGiveBack(this._keyboard);

  double _keyboard;
  set keyboard(double value) {
    if (value == _keyboard) return;
    _keyboard = value;
    markNeedsLayout();
  }

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void performLayout() {
    final RenderBox box = child!;
    box.layout(constraints.loosen().copyWith(maxHeight: double.infinity), parentUsesSize: true);
    size = constraints.constrain(Size(box.size.width, math.max(0, box.size.height - _keyboard)));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => (Offset.zero & size).contains(position) && super.hitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.height <= 0) {
      _clip.layer = null;
      return;
    }
    _clip.layer = context.pushClipRect(needsCompositing, offset, Offset.zero & size, super.paint, oldLayer: _clip.layer);
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
        children: <Widget>[
          for (final (int index, Widget child) in children.indexed) ...<Widget>[
            if (index > 0) SizedBox(width: AppSpacing.actionGap),
            Expanded(child: child),
          ],
        ],
      );
}
