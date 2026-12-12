import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/app_glass.dart';
import '../widgets/app_primitives.dart';

/// One tab of [GlassTabBar].
final class GlassTab {
  const GlassTab({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The iOS 26 tab bar: a clear glass capsule, the selected tab under a lighter lens that slides between
/// tabs. Dragging across the bar carries the lens; lifting the finger opens that tab. [center] sits in the
/// middle slot (the scan button); the lens passes over it and never stops there.
class GlassTabBar extends StatefulWidget {
  const GlassTabBar({super.key, required this.tabs, required this.selected, required this.onSelect, required this.center});

  /// The lens grows a little while a finger carries it, as on iOS.
  static const double carriedScale = 1.08;

  final List<GlassTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;
  final Widget center;

  /// The middle slot, between the first and second half of [tabs].
  int get centerSlot => tabs.length ~/ 2;

  int slotOf(int tab) => tab < centerSlot ? tab : tab + 1;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar> {
  /// The tab under the finger while dragging; null otherwise.
  int? _carried;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final int shown = _carried ?? widget.selected;
    final double inset = AppSpacing.w4;

    return AppGlass(
      borderRadius: BorderRadius.circular(AppSpacing.rPill),
      tint: palette.glassClear,
      child: SizedBox(
        height: AppSpacing.navHeight,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double slot = constraints.maxWidth / (widget.tabs.length + 1);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (DragStartDetails details) => _carry(details.localPosition.dx, slot),
              onHorizontalDragUpdate: (DragUpdateDetails details) => _carry(details.localPosition.dx, slot),
              onHorizontalDragEnd: (DragEndDetails _) => _release(),
              onHorizontalDragCancel: () => setState(() => _carried = null),
              child: Stack(
                children: <Widget>[
                  AnimatedPositioned(
                    duration: AppMotion.of(context, AppMotion.base),
                    curve: AppMotion.enter,
                    left: slot * widget.slotOf(shown) + inset,
                    top: inset,
                    bottom: inset,
                    width: slot - inset * 2,
                    child: AnimatedScale(
                      duration: AppMotion.of(context, AppMotion.fast),
                      scale: _carried == null ? 1 : GlassTabBar.carriedScale,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.glassLens,
                          borderRadius: BorderRadius.circular(AppSpacing.rPill),
                          border: Border.all(color: palette.glassEdge, width: AppSpacing.h2 / 2),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      for (final (int index, GlassTab tab) in widget.tabs.indexed) ...<Widget>[
                        if (index == widget.centerSlot) Expanded(child: Center(child: widget.center)),
                        Expanded(
                          child: _GlassTabItem(tab: tab, selected: index == shown, onTap: () => widget.onSelect(index)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _carry(double dx, double slot) {
    final int at = (dx / slot).floor().clamp(0, widget.tabs.length);

    // Over the middle slot the lens stays where it was.
    if (at == widget.centerSlot) return;
    final int index = at < widget.centerSlot ? at : at - 1;

    if (index == _carried) return;
    AppMotion.selection();
    setState(() => _carried = index);
  }

  void _release() {
    final int? index = _carried;

    setState(() => _carried = null);
    if (index != null) widget.onSelect(index);
  }
}

/// Icon over a small label; the selected one takes the brand colour, the label says the same without colour.
class _GlassTabItem extends StatelessWidget {
  const _GlassTabItem({required this.tab, required this.selected, required this.onTap});

  final GlassTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color colour = selected ? palette.primary : palette.ink;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            AppIcon(tab.icon, size: AppIconSize.small, color: colour),
            SizedBox(height: AppSpacing.h2),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tab.label, maxLines: 1, style: AppTypography.captionStrong(palette).copyWith(color: colour)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round glass button tinted with the brand colour: the scan action in the middle of the bar.
class GlassActionButton extends StatelessWidget {
  const GlassActionButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AppGlass(
          borderRadius: BorderRadius.circular(AppSpacing.navAddButton / 2),
          tint: palette.glassProminent,
          child: SizedBox.square(
            dimension: AppSpacing.navAddButton,
            child: Center(child: AppIcon(icon, color: palette.onPrimary)),
          ),
        ),
      ),
    );
  }
}
