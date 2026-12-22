import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import 'category_color_sheet.dart';

/// One dot per category colour, then one that opens [CategoryColorSheet] for any other colour.
/// The chosen dot carries a check, so colour is not the only signal.
class CategoryTonePicker extends StatelessWidget {
  const CategoryTonePicker({super.key, required this.iconKey, required this.tone, required this.onChanged});

  final String iconKey;

  /// The picked tone; null follows the icon.
  final int? tone;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool custom = CategoryTones.isCustom(tone);
    final int selected = CategoryTones.resolve(iconKey, tone);

    return Wrap(
      spacing: AppSpacing.w12,
      runSpacing: AppSpacing.h12,
      children: <Widget>[
        for (int index = 0; index < CategoryTones.count; index++)
          _ToneDot(
            label: l10n.catToneLabel(index + 1),
            color: palette.categoryColors[index],
            selected: !custom && index == selected,
            onTap: () {
              AppMotion.selection();
              onChanged(index);
            },
          ),
        _ToneDot(
          label: l10n.catColorCustom,
          color: custom ? palette.categoryColor(iconKey, tone: tone) : palette.chip,
          selected: custom,
          icon: AppIcons.customColor,
          onTap: () async {
            final int? picked = await CategoryColorSheet.show(context, iconKey: iconKey, initial: palette.categoryColor(iconKey, tone: tone));

            if (picked != null) onChanged(picked);
          },
        ),
      ],
    );
  }
}

/// A round colour choice; [icon] marks it while it is not the chosen one.
class _ToneDot extends StatelessWidget {
  const _ToneDot({required this.label, required this.color, required this.selected, required this.onTap, this.icon});

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final IconData? mark = selected ? AppIcons.check : icon;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          width: AppSpacing.toneDot,
          height: AppSpacing.toneDot,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: selected ? palette.ink : Colors.transparent, width: 2),
          ),
          child: mark == null ? null : Center(child: AppIcon(mark, size: AppIconSize.small, color: palette.markOn(color))),
        ),
      ),
    );
  }
}
