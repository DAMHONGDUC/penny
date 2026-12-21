import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_primitives.dart';

/// A filter chip: grey when idle, tinted and outlined while it filters; 44 tall to tap, 32 drawn.
class FilterTag extends StatelessWidget {
  const FilterTag({super.key, required this.label, required this.onTap, this.active = false, this.opens = true, this.icon, this.semanticLabel});

  final String label;
  final VoidCallback onTap;

  /// An icon before the label, for the chip that opens every filter at once.
  final IconData? icon;

  /// What screen readers hear in place of [label], when the label alone says too little.
  final String? semanticLabel;

  /// The group is filtering: tinted, outlined, and read as selected.
  final bool active;

  /// An arrow after the label: the chip opens a choice rather than doing something.
  final bool opens;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    // Drawn 32 tall, tapped 44 tall: the row stays compact and the target stays reachable.
    return Semantics(
      button: true,
      selected: active,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: AppSpacing.chipHeight,
              padding: EdgeInsets.only(left: icon == null ? AppSpacing.w12 : AppSpacing.w8, right: opens ? AppSpacing.w8 : AppSpacing.w12),
              decoration: BoxDecoration(
                color: active ? palette.accentSoft : palette.chip,
                borderRadius: BorderRadius.circular(AppSpacing.rPill),
                border: Border.all(color: active ? palette.primary : palette.chip),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon case final IconData leading) ...<Widget>[
                    AppIcon(leading, size: AppIconSize.small, color: active ? palette.primary : palette.ink),
                    SizedBox(width: AppSpacing.w4),
                  ],
                  Text(label, style: AppTypography.captionStrong(palette).copyWith(color: active ? palette.primary : palette.ink)),
                  if (opens) ...<Widget>[
                    SizedBox(width: AppSpacing.w2),
                    AppIcon(AppIcons.expand, size: AppIconSize.small, color: active ? palette.primary : palette.muted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
