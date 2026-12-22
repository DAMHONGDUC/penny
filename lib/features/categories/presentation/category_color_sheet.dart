import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/category_tone.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import 'category_badge.dart';

/// Any colour for a category, by its ARGB channels or its hex code; the two always show the same colour.
/// Pops the colour as a [CategoryTones] value on Save, nothing on close.
class CategoryColorSheet extends StatefulWidget {
  const CategoryColorSheet._({required this.iconKey, required this.initial});

  /// Drawn in the colour being picked, as the preview.
  final String iconKey;
  final Color initial;

  static Future<int?> show(BuildContext context, {required String iconKey, required Color initial}) =>
      AppSheet(child: CategoryColorSheet._(iconKey: iconKey, initial: initial)).show<int>(context);

  @override
  State<CategoryColorSheet> createState() => _CategoryColorSheetState();
}

class _CategoryColorSheetState extends State<CategoryColorSheet> {
  late int _argb = CategoryTones.custom(widget.initial.toARGB32());
  late final TextEditingController _hex = TextEditingController(text: CategoryTones.hexOf(_argb));
  bool _showErrors = false;

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _setChannel(int shift, int value) {
    setState(() {
      _argb = (_argb & ~(0xFF << shift)) | (value << shift);
      _hex.text = CategoryTones.hexOf(_argb);
    });
  }

  /// A half-typed code leaves the colour as it was.
  void _typed(String text) => setState(() => _argb = CategoryTones.parseHex(text) ?? _argb);

  void _save() {
    if (CategoryTones.parseHex(_hex.text) == null) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.of(context).pop<int>(_argb);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(String, int)> channels = <(String, int)>[(l10n.catColorAlpha, 24), (l10n.catColorRed, 16), (l10n.catColorGreen, 8), (l10n.catColorBlue, 0)];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(right: AppSpacing.touchTarget),
          child: Row(
            children: <Widget>[
              CategoryBadge(iconKey: widget.iconKey, tone: _argb),
              SizedBox(width: AppSpacing.w12),
              Expanded(child: Text(l10n.catColorCustom, style: AppTypography.title(palette))),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.h16),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppSectionHeader(l10n.catColorHex),
                SizedBox(height: AppSpacing.h8),
                AppTextField(
                  controller: _hex,
                  hint: CategoryTones.hexOf(widget.initial.toARGB32()),
                  textInputAction: TextInputAction.done,
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')), LengthLimitingTextInputFormatter(CategoryTones.hexLength)],
                  errorText: _showErrors && CategoryTones.parseHex(_hex.text) == null ? l10n.catColorHexInvalid : null,
                  onChanged: _typed,
                ),
                SizedBox(height: AppSpacing.h16),
                for (final (String label, int shift) in channels)
                  _ChannelRow(
                    label: label,
                    value: (_argb >> shift) & 0xFF,
                    min: shift == 24 ? CategoryTones.minAlpha : 0,
                    onChanged: (int value) => _setChannel(shift, value),
                  ),
              ],
            ),
          ),
        ),
        AppBottomActions(inset: false, actions: <Widget>[AppButton(label: l10n.commonSave, onPressed: _save)]),
      ],
    );
  }
}

/// One channel: its name and value over a full-width slider.
class _ChannelRow extends StatelessWidget {
  const _ChannelRow({required this.label, required this.value, required this.min, required this.onChanged});

  static const int max = 255;

  final String label;
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: Text(label, style: AppTypography.body(palette))),
            Text('$value', style: AppTypography.amount(palette)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: palette.primary,
            inactiveTrackColor: palette.chip,
            thumbColor: palette.primary,
            overlayColor: palette.pressed,
            // Flat, like everything else in the app.
            thumbShape: const RoundSliderThumbShape(elevation: 0, pressedElevation: 0),
          ),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            semanticFormatterCallback: (double v) => '$label ${v.round()}',
            onChanged: (double v) {
              FocusManager.instance.primaryFocus?.unfocus();
              onChanged(v.round());
            },
          ),
        ),
      ],
    );
  }
}
