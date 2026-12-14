import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_controls.dart';
import 'app_presenters.dart';
import 'app_primitives.dart';

/// One choice in an [AppOptionSheet].
final class AppOption<T> {
  const AppOption(this.value, this.label, {this.icon, this.leading});

  final T value;
  final String label;
  final IconData? icon;

  /// A widget before the label in place of [icon], such as a brand's mark.
  final Widget? leading;
}

/// A titled list of choices with a check on the current one; pops the picked value.
class AppOptionSheet<T> extends StatelessWidget {
  const AppOptionSheet({super.key, required this.title, required this.options, required this.selected});

  final String title;
  final List<AppOption<T>> options;
  final T selected;

  /// Opens the sheet; null when it is closed without a choice.
  Future<T?> show(BuildContext context) => AppSheet(child: this).show<T>(context);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h12),
        for (final AppOption<T> option in options)
          Semantics(
            button: true,
            selected: option.value == selected,
            inMutuallyExclusiveGroup: true,
            label: option.label,
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.r12),
              onTap: () => Navigator.of(context).pop(option.value),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: AppSpacing.rowHeight),
                child: Row(
                  children: <Widget>[
                    if (option.leading case final Widget mark) ...<Widget>[mark, SizedBox(width: AppSpacing.w12)]
                    else if (option.icon case final IconData icon) ...<Widget>[
                      AppIcon(icon, color: option.value == selected ? palette.primary : palette.muted),
                      SizedBox(width: AppSpacing.w12),
                    ],
                    Expanded(
                      child: Text(
                        option.label,
                        style: option.value == selected ? AppTypography.bodyStrong(palette) : AppTypography.body(palette),
                      ),
                    ),
                    if (option.value == selected) AppIcon(AppIcons.check, color: palette.primary),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A settings row that shows its current choice and opens an [AppOptionSheet].
class AppOptionRow<T> extends StatelessWidget {
  const AppOptionRow({super.key, required this.label, required this.options, required this.selected, required this.onChanged});

  final String label;
  final List<AppOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final String current = options.firstWhere((AppOption<T> option) => option.value == selected, orElse: () => options.first).label;

    return Semantics(
      button: true,
      label: '$label, $current',
      excludeSemantics: true,
      child: AppRow(
        label: label,
        emphasized: true,
        onTap: () async {
          final T? picked = await AppOptionSheet<T>(title: label, options: options, selected: selected).show(context);

          if (picked != null && picked != selected) onChanged(picked);
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(current, style: AppTypography.body(palette).copyWith(color: palette.muted)),
            SizedBox(width: AppSpacing.w4),
            AppIcon(AppIcons.chevron, size: AppIconSize.small, color: palette.muted),
          ],
        ),
      ),
    );
  }
}
