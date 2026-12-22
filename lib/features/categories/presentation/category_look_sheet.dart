import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import 'category_badge.dart';
import 'category_tone_picker.dart';

/// A category's icon and colour; a null tone follows the icon.
typedef CategoryLook = ({String iconKey, int? tone});

/// The one place a category's icon and colour are picked, new or existing: the icons scroll, the colours and Save stay
/// on show under them. Pops the pair on Save, nothing on close.
class CategoryLookSheet extends StatefulWidget {
  const CategoryLookSheet._({required this.initial});

  final CategoryLook initial;

  static Future<CategoryLook?> show(BuildContext context, CategoryLook initial) => AppSheet(child: CategoryLookSheet._(initial: initial)).show<CategoryLook>(context);

  @override
  State<CategoryLookSheet> createState() => _CategoryLookSheetState();
}

class _CategoryLookSheetState extends State<CategoryLookSheet> {
  static const int _columns = 6;

  final Random _random = Random();
  late String _iconKey = widget.initial.iconKey;
  late int? _tone = widget.initial.tone;

  /// The icons on offer, with the category's own first when it is no longer one of them.
  late final List<String> _icons = <String>[if (!AppIcons.pickable.contains(_iconKey)) _iconKey, ...AppIcons.pickable];

  /// Opens one row above the icon in use, so it is on show.
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: max(0, _icons.indexOf(_iconKey) ~/ _columns - 1) * (AppSpacing.categoryCircle + AppSpacing.h8),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Any colour but the one showing, so the button always changes something.
  void _randomTone() {
    final int current = CategoryTones.resolve(_iconKey, _tone);
    final int next = (current + 1 + _random.nextInt(CategoryTones.count - 1)) % CategoryTones.count;

    AppMotion.selection();
    setState(() => _tone = next);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // The badge previews the pair; in the grid the picked icon is filled, so its colour does not show there.
        Padding(
          padding: EdgeInsets.only(right: AppSpacing.touchTarget),
          child: Row(
            children: <Widget>[
              CategoryBadge(iconKey: _iconKey, tone: _tone),
              SizedBox(width: AppSpacing.w12),
              Expanded(child: Text(l10n.categoriesLook, style: AppTypography.title(palette))),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.h16),
        Flexible(
          child: GridView.builder(
            controller: _scroll,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _columns,
              mainAxisSpacing: AppSpacing.h8,
              crossAxisSpacing: AppSpacing.w8,
              mainAxisExtent: AppSpacing.categoryCircle,
            ),
            itemCount: _icons.length,
            itemBuilder: (BuildContext _, int index) {
              final String key = _icons[index];

              return Semantics(
                button: true,
                selected: key == _iconKey,
                label: l10n.catIconLabel(index + 1),
                excludeSemantics: true,
                child: InkResponse(
                  onTap: () {
                    AppMotion.selection();
                    setState(() => _iconKey = key);
                  },
                  child: Center(child: CategoryBadge(iconKey: key, tone: _tone, selected: key == _iconKey)),
                ),
              );
            },
          ),
        ),
        const AppDivider(),
        SizedBox(height: AppSpacing.h8),
        AppSectionHeader(
          l10n.catToneHeader,
          action: TextButton.icon(
            onPressed: _randomTone,
            icon: AppIcon(AppIcons.shuffle, size: AppIconSize.small, color: palette.primary),
            label: Text(l10n.catToneRandom, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
          ),
        ),
        SizedBox(height: AppSpacing.h8),
        CategoryTonePicker(iconKey: _iconKey, tone: _tone, onChanged: (int tone) => setState(() => _tone = tone)),
        AppBottomActions(
          inset: false,
          actions: <Widget>[AppButton(label: l10n.commonSave, onPressed: () => Navigator.of(context).pop<CategoryLook>((iconKey: _iconKey, tone: _tone)))],
        ),
      ],
    );
  }
}
