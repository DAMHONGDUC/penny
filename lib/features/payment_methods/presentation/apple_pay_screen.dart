import 'dart:async';
import 'dart:io' show Platform;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_step.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../l10n/app_localizations.dart';

/// Apple Pay to Penny: iOS lets no app create an automation, so the button opens a new one in Shortcuts and the steps say
/// what to pick. The action they add is Penny's own (`LogToPennyIntent` in ios/Runner), so there is nothing to paste.
class ApplePayScreen extends StatefulWidget {
  const ApplePayScreen({super.key, this.osVersion});

  /// The phone's own when null; tests pass one.
  final String? osVersion;

  /// From here Shortcuts keeps the trigger inside the shortcut, so the steps differ.
  static const int triggerInShortcutFromIos = 27;

  /// What "Try it" fills in, as Wallet would hand it over.
  static const String sampleAmount = '₫314.000';

  /// Shortcuts, straight on its list of automation triggers.
  static final Uri newAutomation = Uri.parse('shortcuts://create-automation');

  @override
  State<ApplePayScreen> createState() => _ApplePayScreenState();
}

class _ApplePayScreenState extends State<ApplePayScreen> {
  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int ios = AppLook.iosMajor(widget.osVersion ?? Platform.operatingSystemVersion) ?? 0;
    final List<String> steps = ios >= ApplePayScreen.triggerInShortcutFromIos
        ? <String>[l10n.applePayNewStep1, l10n.applePayNewStep2, l10n.applePayNewStep3, l10n.applePayNewStep4, l10n.applePayNewStep5]
        : <String>[l10n.applePayStep1, l10n.applePayStep2, l10n.applePayStep3, l10n.applePayStep4, l10n.applePayStep5];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.applePayTitle),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(label: l10n.applePayTry, variant: AppButtonVariant.secondary, onPressed: () => _try(context)),
          AppButton(label: l10n.applePaySetup, icon: AppIcons.settings, onPressed: _setUp),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h24),
        children: <Widget>[
          Text(l10n.applePayIntro, style: AppTypography.body(palette)),
          SizedBox(height: AppSpacing.sectionGap),
          AppCardSection(
            title: l10n.applePaySteps,
            info: AppInfoButton(title: l10n.applePayTitle, message: l10n.applePayLimits),
            child: Padding(padding: EdgeInsets.all(AppSpacing.w16), child: AppSteps(steps)),
          ),
        ],
      ),
    );
  }

  Future<void> _setUp() async {
    try {
      final bool opened = await launchUrl(ApplePayScreen.newAutomation, mode: LaunchMode.externalApplication);

      AppLogger.info(LogFlow.settings, 'applePay/newAutomation', 'Shortcuts asked to open a new automation', <String, Object?>{'opened': opened});
      if (!opened && mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    } catch (error, stack) {
      AppLogger.error(LogFlow.settings, 'applePay/newAutomation', 'could not open Shortcuts', error, stack);
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  /// Opens the add screen through the same query the link carries, so the parsing is what the shortcut gets.
  void _try(BuildContext context) {
    final Uri uri = Uri(
      path: AppRoutes.add,
      queryParameters: <String, String>{AppRoutes.amountParam: ApplePayScreen.sampleAmount, AppRoutes.noteParam: AppLocalizations.of(context).applePaySampleMerchant, AppRoutes.sampleParam: '1'},
    );

    unawaited(context.push(uri.toString()));
  }
}
