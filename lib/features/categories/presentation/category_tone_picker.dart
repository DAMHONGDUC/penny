import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';

/// One dot per category colour; the chosen one carries a check, so colour is not the only signal.
class CategoryTonePicker extends StatelessWidget {
  const CategoryTonePicker({super.key, required this.selected, required this.onChanged});

  /// The tone in use: the picked one, or the icon's.
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Wrap(
      spacing: AppSpacing.w12,
      runSpacing: AppSpacing.h12,
      children: <Widget>[
        for (int tone = 0; tone < CategoryTones.count; tone++)
          Semantics(
            button: true,
            selected: tone == selected,
            label: l10n.catToneLabel(tone + 1),
            excludeSemantics: true,
            child: InkResponse(
              onTap: () {
                AppMotion.selection();
                onChanged(tone);
              },
              child: AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.fast),
                width: AppSpacing.toneDot,
                height: AppSpacing.toneDot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.categoryColors[tone],
                  border: Border.all(color: tone == selected ? palette.ink : Colors.transparent, width: 2),
                ),
                child: tone == selected ? Center(child: AppIcon(AppIcons.check, size: AppIconSize.small, color: palette.onPrimary)) : null,
              ),
            ),
          ),
      ],
    );
  }
}
