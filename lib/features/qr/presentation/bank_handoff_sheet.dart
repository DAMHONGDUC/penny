import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_step.dart';
import '../../../l10n/app_localizations.dart';

/// Shown before the bank app opens, since nothing Penny says can be read once it has: how to pick the saved code so the
/// bank fills the transfer in. Only for an app with no link that takes the code (`BankApp.codeLink`).
class BankHandoffSheet extends StatelessWidget {
  const BankHandoffSheet({super.key, required this.bank, required this.carriesAmount});

  final String bank;

  /// The saved code has the amount in it; otherwise the amount is on the clipboard to paste.
  final bool carriesAmount;

  /// True when the user chose to open the bank app.
  static Future<bool> show(BuildContext context, {required String bank, required bool carriesAmount}) async =>
      await AppSheet(child: BankHandoffSheet(bank: bank, carriesAmount: carriesAmount)).show<bool>(context) ?? false;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Clear of the sheet's close button at the right.
        Padding(
          padding: EdgeInsets.only(right: AppSpacing.w24 + AppSpacing.w16),
          child: Text(l10n.bankHandoffTitle, style: AppTypography.title(palette)),
        ),
        SizedBox(height: AppSpacing.h16),
        Flexible(
          child: SingleChildScrollView(
            child: AppSteps(<String>[
              l10n.bankHandoffStep1(bank),
              l10n.bankHandoffStep2(bank),
              if (carriesAmount) l10n.bankHandoffStep3 else l10n.bankHandoffStep3Paste,
            ]),
          ),
        ),
        SizedBox(height: AppSpacing.h24),
        AppButton(label: l10n.bankHandoffOpen(bank), onPressed: () => Navigator.of(context).pop(true)),
      ],
    );
  }
}
