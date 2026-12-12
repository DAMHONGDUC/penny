import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';

/// How to make Shortcuts open Penny after each Apple Pay payment; the app cannot create the automation itself.
class ApplePayScreen extends StatelessWidget {
  const ApplePayScreen({super.key});

  /// What "Thử ngay" fills in, as Wallet would hand it over.
  static const String sampleAmount = '₫314.000';
  static const String sampleMerchant = 'Siêu thị';

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> steps = <String>[l10n.applePayStep1, l10n.applePayStep2, l10n.applePayStep3, l10n.applePayStep4, l10n.applePayStep5];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.applePayTitle),
      bottomNavigationBar: AppBottomActions(
        actions: <Widget>[
          AppButton(label: l10n.applePayTry, variant: AppButtonVariant.secondary, onPressed: () => _try(context)),
          AppButton(label: l10n.applePayCopy, icon: AppIcons.copy, onPressed: () => _copy(context, l10n)),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h24),
        children: <Widget>[
          Text(l10n.applePayIntro, style: AppTypography.body(palette)),
          SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(l10n.applePaySteps),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.w16),
              child: Column(
                children: <Widget>[
                  for (int index = 0; index < steps.length; index++) ...<Widget>[
                    if (index > 0) SizedBox(height: AppSpacing.h12),
                    _Step(number: index + 1, text: steps[index]),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(l10n.applePayLink),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.w16),
              child: SelectableText(AppRoutes.applePayLink, style: AppTypography.bodyStrong(palette)),
            ),
          ),
          SizedBox(height: AppSpacing.h12),
          Text(l10n.applePayLimits, style: AppTypography.caption(palette)),
        ],
      ),
    );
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
      queryParameters: <String, String>{AppRoutes.amountParam: sampleAmount, AppRoutes.noteParam: sampleMerchant, AppRoutes.sampleParam: '1'},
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
