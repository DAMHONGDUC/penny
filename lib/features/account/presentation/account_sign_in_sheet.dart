import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/account_gateway.dart';

/// Apple or Google, both through Firebase Auth; pops the chosen [AccountProvider].
class AccountSignInSheet extends StatelessWidget {
  const AccountSignInSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: AppSpacing.h16),
        Text(l10n.storageSignInTitle, style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h8),
        Text(l10n.storageSignInBody, style: AppTypography.body(palette).copyWith(color: palette.muted)),
        SizedBox(height: AppSpacing.h24),
        AppButton(label: l10n.storageSignInApple, onPressed: () => context.pop(AccountProvider.apple)),
        SizedBox(height: AppSpacing.h20),
        AppButton(label: l10n.storageSignInGoogle, variant: AppButtonVariant.secondary, onPressed: () => context.pop(AccountProvider.google)),
      ],
    );
  }
}
