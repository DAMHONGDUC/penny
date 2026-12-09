import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/qr/presentation/pending_prompt.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_primitives.dart';
import 'app_routes.dart';

/// Bottom bar of the three tabs with the add button in the middle (thumb zone).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: PendingPrompt(child: shell),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(color: palette.surface, border: Border(top: BorderSide(color: palette.line))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppSpacing.buttonHeight + AppSpacing.h8,
            child: Row(
              children: <Widget>[
                _Tab(icon: AppIcons.home, label: l10n.navHome, selected: shell.currentIndex == 0, onTap: () => _go(0)),
                _Tab(icon: AppIcons.stats, label: l10n.navStats, selected: shell.currentIndex == 1, onTap: () => _go(1)),
                Expanded(child: Center(child: _AddButton(label: l10n.navAdd))),
                _Tab(icon: AppIcons.settings, label: l10n.navSettings, selected: shell.currentIndex == 2, onTap: () => _go(2)),
              ],
            ),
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
        child: InkResponse(
          onTap: onTap,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h8),
              decoration: BoxDecoration(color: selected ? palette.accentSoft : Colors.transparent, borderRadius: BorderRadius.circular(AppSpacing.rPill)),
              child: AppIcon(icon, size: AppIconSize.large, color: selected ? palette.primary : palette.muted),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: palette.primary,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.push(AppRoutes.add),
          child: SizedBox.square(dimension: AppSpacing.buttonHeight, child: Center(child: AppIcon(AppIcons.add, size: AppIconSize.large, color: palette.onPrimary))),
        ),
      ),
    );
  }
}
