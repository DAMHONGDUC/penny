import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/bills/presentation/bill_upload_retry.dart';
import '../../features/qr/presentation/pending_prompt.dart';
import '../../features/receipt/presentation/receipt_inbox.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../widgets/app_primitives.dart';
import 'app_routes.dart';
import 'glass_tab_bar.dart';

/// Floating bar (02): Overview, Transactions, add in the middle (thumb zone), Statistics, Settings.
/// Screens scroll under it and end with [AppSpacing.navClearance] so the last row stays reachable.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  static const int home = 0;
  static const int transactions = 1;
  static const int stats = 2;
  static const int settings = 3;

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget tabs = SizedBox(
      height: AppSpacing.navHeight,
      child: Row(
        children: <Widget>[
          _Tab(icon: AppIcons.home, label: l10n.navHome, selected: shell.currentIndex == home, onTap: () => _go(home)),
          _Tab(icon: AppIcons.list, label: l10n.navTransactions, selected: shell.currentIndex == transactions, onTap: () => _go(transactions)),
          Expanded(child: Center(child: _ScanButton(label: l10n.scanTitle))),
          _Tab(icon: AppIcons.stats, label: l10n.navStats, selected: shell.currentIndex == stats, onTap: () => _go(stats)),
          _Tab(icon: AppIcons.settings, label: l10n.navSettings, selected: shell.currentIndex == settings, onTap: () => _go(settings)),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: palette.background,
      extendBody: true,
      body: ReceiptInbox(child: BillUploadRetry(child: PendingPrompt(child: shell))),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.navInset),
          // Liquid Glass: the iOS 26 tab bar, the scan button floating beside it.
          child: context.look.glass
              ? GlassTabBar(
                  tabs: <GlassTab>[
                    GlassTab(icon: AppIcons.home, label: l10n.navHome),
                    GlassTab(icon: AppIcons.list, label: l10n.navTransactions),
                    GlassTab(icon: AppIcons.stats, label: l10n.navStats),
                    GlassTab(icon: AppIcons.settings, label: l10n.navSettings),
                  ],
                  selected: shell.currentIndex,
                  onSelect: _go,
                  trailing: GlassActionButton(icon: AppIcons.qr, label: l10n.scanTitle, onTap: () => context.push(AppRoutes.scan)),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.r32),
                    boxShadow: <BoxShadow>[
                      BoxShadow(color: palette.shadow, blurRadius: AppSpacing.r4, offset: Offset(0, AppSpacing.h2 / 2)),
                      BoxShadow(color: palette.floatShadow, blurRadius: AppSpacing.r32, offset: Offset(0, AppSpacing.h12)),
                    ],
                  ),
                  child: tabs,
                ),
        ),
      ),
    );
  }

  void _go(int index) {
    AppMotion.selection();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }
}

/// Icon only, centred; the selected tab turns primary (owner's call). Screen readers get the selected state.
class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        // No ripple or highlight on the bar: the icon colour shows the change.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: AppSpacing.navHeight,
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.fast),
                child: AppIcon(icon, key: ValueKey<bool>(selected), color: selected ? palette.primary : palette.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The centre of the bar: scan a VietQR, the quickest way to log a payment.
class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.scan),
        child: Container(
          width: AppSpacing.navAddButton,
          height: AppSpacing.navAddButton,
          decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
          child: Center(child: AppIcon(AppIcons.qr, color: palette.onPrimary)),
        ),
      ),
    );
  }
}
