import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_env.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';

/// Apple Pay → Penny in two taps' worth of setup. iOS lets no app create a Shortcuts automation, so the screen does
/// what it can: "Thêm phím tắt" adds Penny's ready-made shortcut from iCloud, then "Bật tự chạy" says the one thing
/// left (the automation that runs it after each tap to pay). The hand-made URL route stays under "Cài thủ công".
class ApplePayScreen extends StatefulWidget {
  const ApplePayScreen({super.key});

  /// What "Thử ngay" fills in, as Wallet would hand it over.
  static const String sampleAmount = '₫314.000';
  static const String sampleMerchant = 'Siêu thị';

  /// Opens the Shortcuts app itself, for the automation step.
  static final Uri shortcutsApp = Uri.parse('shortcuts://');

  @override
  State<ApplePayScreen> createState() => _ApplePayScreenState();
}

class _ApplePayScreenState extends State<ApplePayScreen> {
  /// The ready-made shortcut is not published yet: the manual steps are all there is, so they start open.
  late bool _manual = AppEnv.applePayShortcutUrl.isEmpty;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ready = AppEnv.applePayShortcutUrl.isNotEmpty;
    final List<String> manualSteps = <String>[l10n.applePayStep1, l10n.applePayStep2, l10n.applePayStep3, l10n.applePayStep4, l10n.applePayStep5];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.applePayTitle),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(label: l10n.applePayTry, variant: AppButtonVariant.secondary, onPressed: () => _try(context)),
          ready
              ? AppButton(label: l10n.applePayAddShortcut, icon: AppIcons.add, onPressed: () => _open(Uri.parse(AppEnv.applePayShortcutUrl), 'shortcut'))
              : AppButton(label: l10n.applePayCopy, icon: AppIcons.copy, onPressed: () => _copy(context, l10n)),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h24),
        children: <Widget>[
          Text(l10n.applePayIntro, style: AppTypography.body(palette)),
          if (ready) ...<Widget>[
            SizedBox(height: AppSpacing.sectionGap),
            AppCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.w16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _Step(number: 1, text: l10n.applePayQuick1),
                    SizedBox(height: AppSpacing.h12),
                    _Step(number: 2, text: l10n.applePayQuick2),
                    SizedBox(height: AppSpacing.h12),
                    AppButton(
                      label: l10n.applePayOpenShortcuts,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => _open(ApplePayScreen.shortcutsApp, 'shortcuts app'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: AppSpacing.sectionGap),
          // The hand-made route: tucked away once the ready-made shortcut exists.
          InkWell(
            onTap: () => setState(() => _manual = !_manual),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppSectionHeader(l10n.applePaySteps, info: AppInfoButton(title: l10n.applePayTitle, message: l10n.applePayLimits)),
                  ),
                ),
                AppIcon(_manual ? AppIcons.chevronUp : AppIcons.chevronDown, size: AppIconSize.small, color: palette.muted),
              ],
            ),
          ),
          if (_manual) ...<Widget>[
            SizedBox(height: AppSpacing.h8),
            AppCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.w16),
                child: Column(
                  children: <Widget>[
                    for (int index = 0; index < manualSteps.length; index++) ...<Widget>[
                      if (index > 0) SizedBox(height: AppSpacing.h12),
                      _Step(number: index + 1, text: manualSteps[index]),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.h12),
            AppCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.w16),
                child: Row(
                  children: <Widget>[
                    Expanded(child: SelectableText(AppRoutes.applePayLink, style: AppTypography.bodyStrong(palette))),
                    IconButton(tooltip: l10n.applePayCopy, onPressed: () => _copy(context, l10n), icon: AppIcon(AppIcons.copy, color: palette.primary)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _open(Uri link, String what) async {
    try {
      final bool opened = await launchUrl(link, mode: LaunchMode.externalApplication);

      AppLogger.info(LogFlow.settings, 'apple pay open', <String, Object?>{'what': what, 'opened': opened});
      if (!opened && mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    } catch (error, stack) {
      AppLogger.error(LogFlow.settings, 'apple pay open failed', error, stack, <String, Object?>{'what': what});
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _copy(BuildContext context, AppLocalizations l10n) async {
    try {
      await Clipboard.setData(const ClipboardData(text: AppRoutes.applePayLink));
      AppLogger.info(LogFlow.settings, 'apple pay link copied');
      if (!context.mounted) return;
      AppNotice(message: l10n.applePayCopied, kind: AppNoticeKind.success).show(context);
    } catch (error, stack) {
      AppLogger.error(LogFlow.settings, 'apple pay link copy failed', error, stack);
    }
  }

  /// Opens the add screen through the same query the link carries, so the parsing is what the shortcut gets.
  void _try(BuildContext context) {
    final Uri uri = Uri(
      path: AppRoutes.add,
      queryParameters: <String, String>{AppRoutes.amountParam: ApplePayScreen.sampleAmount, AppRoutes.noteParam: ApplePayScreen.sampleMerchant, AppRoutes.sampleParam: '1'},
    );

    unawaited(context.push(uri.toString()));
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: AppSpacing.w24,
          height: AppSpacing.w24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: palette.accentSoft, shape: BoxShape.circle),
          child: Text('$number', style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
        ),
        SizedBox(width: AppSpacing.w12),
        Expanded(child: Text(text, style: AppTypography.body(palette))),
      ],
    );
  }
}
