import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../l10n/app_localizations.dart';
import 'app_presenters.dart';

/// One choice in an [AppOptionSheet].
typedef AppOption<T> = SDOption<T>;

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
    return SDOptionSheet<T>(title: title, options: options, selected: selected);
  }
}

/// A settings row that shows its current choice and opens its options in a sheet.
class AppOptionRow<T> extends StatelessWidget {
  const AppOptionRow({super.key, required this.label, required this.options, required this.selected, required this.onChanged});

  final String label;
  final List<AppOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
        return SDOptionRow<T>(
          label: label,
          options: options,
          selected: selected,
          onChanged: onChanged,
          closeLabel: AppLocalizations.of(context).commonClose,
        );
      }
}
