import '../../../core/widgets/app_round_icon.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../bills/providers.dart';
import '../providers.dart';
import 'wallet_mark.dart';

/// Every way to pay and the quickest way to get each one into Penny. Apple Pay asks for its
/// shortcut until the shortcut has opened Penny once; after that it no longer asks.
class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool applePayReady = ref.watch(applePayReadyProvider);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.paymentMethodsTitle),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h24),
          children: <Widget>[
            Text(l10n.paymentMethodsIntro, style: AppTypography.body(palette).copyWith(color: palette.muted)),
            SizedBox(height: AppSpacing.h16),
            if (!context.android) ...<Widget>[
              _MethodCard(
                icon: AppIcons.applePay,
                mark: WalletMark(walletId: WalletMark.applePay, size: AppSpacing.rowIcon),
                title: l10n.paymentApplePayTitle,
                body: applePayReady ? l10n.paymentApplePayReady : l10n.paymentApplePayBody,
                ready: applePayReady,
                action: applePayReady ? null : _Action(l10n.paymentSetUp, () => unawaited(context.push(AppRoutes.applePay))),
              ),
              SizedBox(height: AppSpacing.h12),
            ],
            _MethodCard(
              icon: AppIcons.qr,
              title: l10n.paymentQrTitle,
              body: context.android ? l10n.paymentQrBodyAndroid : l10n.paymentQrBody,
              action: _Action(l10n.scanTitle, () => unawaited(context.push(AppRoutes.scan))),
            ),
            SizedBox(height: AppSpacing.h12),
            if (ref.watch(billPhotosProvider)) ...<Widget>[
              _MethodCard(
                icon: AppIcons.camera,
                title: l10n.paymentCardTitle,
                body: l10n.paymentCardBody,
                action: _Action(l10n.homeQuickBill, () => unawaited(context.push('${AppRoutes.scan}?${AppRoutes.modeParam}=${AppRoutes.receiptMode}'))),
              ),
              SizedBox(height: AppSpacing.h12),
            ],
            _MethodCard(
              icon: AppIcons.add,
              title: l10n.paymentCashTitle,
              body: l10n.paymentCashBody,
              action: _Action(l10n.homeQuickManual, () => unawaited(context.push(AppRoutes.add))),
            ),
          ],
        ),
      ),
    );
  }
}

/// The one button a method card offers.
final class _Action {
  const _Action(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

/// A method: icon, name and status, how to record it, and the button that does it.
class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.icon, required this.title, required this.body, this.ready = true, this.action, this.mark});

  final IconData icon;

  /// A brand's own mark in place of the icon circle (Apple Pay).
  final Widget? mark;
  final String title;
  final String body;
  /// Works now, or needs setup first; the tag says which.
  final bool ready;
  final _Action? action;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final _Action? action = this.action;

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                mark ??
                    AppRoundIcon(icon),
                SizedBox(width: AppSpacing.w12),
                Expanded(child: Text(title, style: AppTypography.bodyStrong(palette))),
                _Badge(label: ready ? l10n.paymentReady : l10n.paymentNeedsSetup, done: ready),
              ],
            ),
            SizedBox(height: AppSpacing.h12),
            Text(body, style: AppTypography.body(palette).copyWith(color: palette.muted)),
            if (action != null) ...<Widget>[
              SizedBox(height: AppSpacing.h16),
              SizedBox(
                width: double.infinity,
                child: AppButton(label: action.label, variant: AppButtonVariant.secondary, onPressed: action.onTap),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Ready" / "Needs setup": an icon says it too, not the colour alone.
class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color colour = done ? palette.income : palette.primary;

    return DecoratedBox(
      decoration: BoxDecoration(color: done ? palette.incomeSoft : palette.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.w8, vertical: AppSpacing.h4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(done ? AppIcons.check : AppIcons.info, size: AppIconSize.small, color: colour),
            SizedBox(width: AppSpacing.w4),
            Text(label, style: AppTypography.captionStrong(palette).copyWith(color: colour)),
          ],
        ),
      ),
    );
  }
}
