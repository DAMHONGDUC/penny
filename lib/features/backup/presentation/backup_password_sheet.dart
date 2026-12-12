import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';

/// Asks for the backup password; pops with it, or with null when cancelled.
class BackupPasswordSheet extends StatefulWidget {
  const BackupPasswordSheet({super.key, required this.title, required this.body, required this.confirmLabel});

  /// Argon2id makes guessing slow; length is what keeps it slow enough.
  static const int minLength = 8;

  final String title;
  final String body;
  final String confirmLabel;

  @override
  State<BackupPasswordSheet> createState() => _BackupPasswordSheetState();
}

class _BackupPasswordSheetState extends State<BackupPasswordSheet> {
  final TextEditingController _password = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.title, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h8),
        Text(widget.body, style: AppTypography.body(palette).copyWith(color: palette.muted)),
        SizedBox(height: AppSpacing.h16),
        AppTextField(
          controller: _password,
          autofocus: true,
          obscureText: true,
          hint: l10n.backupPasswordHint,
          textInputAction: TextInputAction.done,
          errorText: _showError ? l10n.backupPasswordShort : null,
          onSubmitted: (String _) => _submit(),
        ),
        SizedBox(height: AppSpacing.h16),
        AppButton(label: widget.confirmLabel, onPressed: _submit),
        SizedBox(height: AppSpacing.actionGap),
        AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }

  void _submit() {
    if (_password.text.length < BackupPasswordSheet.minLength) {
      setState(() => _showError = true);

      return;
    }
    Navigator.of(context).pop(_password.text);
  }
}
