import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/bills/presentation/bill_upload_retry.dart';
import '../../features/qr/presentation/pending_prompt.dart';
import '../../features/receipt/presentation/receipt_inbox.dart';
import '../../features/transactions/presentation/location_ask.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import '../widgets/app_primitives.dart';
import 'app_routes.dart';
import 'glass_tab_bar.dart';

/// Floating bar (02): Overview, Transactions, the quick note in the middle (thumb zone), Statistics, Settings.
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
          Expanded(child: Center(child: _NoteButton(label: l10n.quickNoteTitle))),
          _Tab(icon: AppIcons.stats, label: l10n.navStats, selected: shell.currentIndex == stats, onTap: () => _go(stats)),
          _Tab(icon: AppIcons.settings, label: l10n.navSettings, selected: shell.currentIndex == settings, onTap: () => _go(settings)),
        ],
      ),
    );

    final Widget screen = Scaffold(
      backgroundColor: palette.background,
      extendBody: true,
      body: ReceiptInbox(child: BillUploadRetry(child: PendingPrompt(child: LocationAsk(child: shell)))),
      bottomNavigationBar: context.android ? _AndroidTabs(selected: shell.currentIndex, onSelect: _go) : SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.navInset),
          // Liquid Glass: the iOS 26 tab bar, the quick note in its middle.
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
                  center: GlassActionButton(icon: AppIcons.quickNote, label: l10n.quickNoteTitle, onTap: () => context.push(AppRoutes.quickNote)),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.r32),
                    // A hairline, not a shadow: nothing hovers (owner's rule).
                    border: Border.all(color: palette.line, width: AppSpacing.hairline),
                  ),
                  child: tabs,
                ),
        ),
      ),
    );

    if (!context.android) return screen;

    // Android's back goes to the first tab before it leaves the app.
    return PopScope(
      canPop: shell.currentIndex == home,
      onPopInvokedWithResult: (bool popped, Object? _) {
        if (!popped) shell.goBranch(home);
      },
      child: screen,
    );
  }

  void _go(int index) {
    AppMotion.selection();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }
}

/// Material's navigation bar: the bar runs to the screen's edges, every tab has its label and the picked one a pill.
class _AndroidTabs extends StatelessWidget {
  const _AndroidTabs({required this.selected, required this.onSelect});

  /// Where the quick note stands among the tabs; it opens a screen and is never the picked one.
  static const int note = 2;

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(color: palette.surface, border: Border(top: BorderSide(color: palette.line, width: AppSpacing.hairline))),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: AppSpacing.androidNavHeight,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: palette.accentSoft,
          labelTextStyle: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            final bool on = states.contains(WidgetState.selected);

            return AppTypography.note(palette).copyWith(letterSpacing: 0, color: on ? palette.primary : palette.muted);
          }),
        ),
        child: NavigationBar(
          selectedIndex: selected < note ? selected : selected + 1,
          onDestinationSelected: (int index) {
            if (index == note) {
              context.push(AppRoutes.quickNote);

              return;
            }
            onSelect(index < note ? index : index - 1);
          },
          destinations: <Widget>[
            _destination(palette, AppIcons.home, l10n.navHome, on: AppIcons.homeOn),
            _destination(palette, AppIcons.list, l10n.navTransactions),
            NavigationDestination(icon: AppIcon(AppIcons.quickNote, color: palette.primary), label: l10n.quickNoteTitle),
            _destination(palette, AppIcons.stats, l10n.navStats),
            _destination(palette, AppIcons.settings, l10n.navSettings),
          ],
        ),
      ),
    );
  }

  static NavigationDestination _destination(AppPalette palette, IconData icon, String label, {IconData? on}) {
    return NavigationDestination(
      icon: AppIcon(icon, color: palette.muted),
      selectedIcon: AppIcon(on ?? icon, color: palette.primary),
      label: label,
    );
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

/// The centre of the bar: the quick note, one sentence to log a payment.
class _NoteButton extends StatelessWidget {
  const _NoteButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => context.push(AppRoutes.quickNote),
        child: Container(
          width: AppSpacing.navAddButton,
          height: AppSpacing.navAddButton,
          decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
          child: Center(child: AppIcon(AppIcons.quickNote, color: palette.onPrimary)),
        ),
      ),
    );
  }
}
