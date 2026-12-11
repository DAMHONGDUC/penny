import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/bootstrap/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/data/backup_files.dart';
import '../../backup/domain/backup_service.dart';
import '../../backup/presentation/backup_password_sheet.dart';
import '../../backup/providers.dart';
import '../../bills/providers.dart';
import '../../demo/providers.dart';
import '../../lock/providers.dart';
import '../providers.dart';

/// Settings (07): storage and backup, security, appearance, delete everything.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool lockEnabled = ref.watch(lockProvider).enabled;
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final AppLanguage language = ref.watch(languageProvider) ?? AppLanguage.values.asNameMap()[Localizations.localeOf(context).languageCode] ?? AppLanguage.vi;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h12, AppSpacing.gutter, AppSpacing.navClearance(context)),
        children: <Widget>[
          Text(l10n.navSettings, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          const _StorageCard(),
          SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(l10n.settingsManage),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: Column(
              children: <Widget>[
                _LinkRow(icon: AppIcons.qr, label: l10n.fixedBillsTitle, route: AppRoutes.fixedBills),
                const AppDivider(),
                _LinkRow(icon: AppIcons.budget, label: l10n.budgetTitle, route: AppRoutes.budget),
                const AppDivider(),
                _LinkRow(icon: AppIcons.categories, label: l10n.categoriesTitle, route: AppRoutes.categories),
                const AppDivider(),
                _LinkRow(icon: AppIcons.applePay, label: l10n.applePayTitle, route: AppRoutes.applePay),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(l10n.settingsData),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: Column(
              children: <Widget>[
                _LinkRow(icon: AppIcons.receipt, label: l10n.billsTitle, route: AppRoutes.bills),
                const AppDivider(),
                _LinkRow(icon: AppIcons.export, label: l10n.exportTitle, route: AppRoutes.export),
                const AppDivider(),
                AppRow(
                  label: l10n.settingsDemo,
                  subtitle: l10n.settingsDemoBody,
                  trailing: AppSwitch(value: ref.watch(demoDataProvider), semanticLabel: l10n.settingsDemo, onChanged: (bool on) => _setDemo(context, ref, on)),
                ),
                const AppDivider(),
                AppRow(
                  label: l10n.settingsOsBackup,
                  subtitle: l10n.settingsOsBackupBody,
                  trailing: AppSwitch(value: ref.watch(osBackupProvider), semanticLabel: l10n.settingsOsBackup, onChanged: (bool on) => _setOsBackup(context, ref, on)),
                ),
                const AppDivider(),
                AppRow(
                  label: l10n.settingsBillAlbum,
                  subtitle: l10n.settingsBillAlbumBody,
                  trailing: AppSwitch(
                    value: ref.watch(billAlbumProvider),
                    semanticLabel: l10n.settingsBillAlbum,
                    onChanged: (bool on) => ref.read(billAlbumProvider.notifier).set(on),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(l10n.settingsSecurity),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: AppRow(
              label: l10n.settingsBiometric,
              emphasized: true,
              trailing: AppSwitch(value: lockEnabled, semanticLabel: l10n.settingsBiometric, onChanged: (bool value) => _setLock(context, ref, value)),
            ),
          ),
          SizedBox(height: AppSpacing.h12),
          AppCard(
            child: Column(
              children: <Widget>[
                AppOptionRow<ThemeMode>(
                  label: l10n.settingsAppearance,
                  options: <AppOption<ThemeMode>>[
                    AppOption<ThemeMode>(ThemeMode.system, l10n.themeSystem, icon: AppIcons.themeAuto),
                    AppOption<ThemeMode>(ThemeMode.light, l10n.themeLight, icon: AppIcons.themeLight),
                    AppOption<ThemeMode>(ThemeMode.dark, l10n.themeDark, icon: AppIcons.themeDark),
                  ],
                  selected: themeMode,
                  onChanged: (ThemeMode mode) => ref.read(themeModeProvider.notifier).select(mode),
                ),
                const AppDivider(),
                AppOptionRow<AppLanguage>(
                  label: l10n.settingsLanguage,
                  options: <AppOption<AppLanguage>>[
                    AppOption<AppLanguage>(AppLanguage.vi, l10n.languageVi),
                    AppOption<AppLanguage>(AppLanguage.en, l10n.languageEn),
                  ],
                  selected: language,
                  onChanged: (AppLanguage value) => ref.read(languageProvider.notifier).select(value),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.h24),
          Center(
            child: TextButton(
              onPressed: () => _deleteAll(context, ref),
              child: Text(l10n.settingsDeleteAll, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setDemo(BuildContext context, WidgetRef ref, bool on) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(demoActionsProvider).set(on, l10n);
    } catch (error) {
      // Logged with its stack where it failed.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _setLock(BuildContext context, WidgetRef ref, bool enabled) async {
    final bool done = await ref.read(lockProvider.notifier).setEnabled(enabled, AppLocalizations.of(context).lockReason);

    if (!done) await AppMotion.failure();
  }

  static Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? password = await AppSheet(
      child: BackupPasswordSheet(title: l10n.backupPasswordTitle, body: l10n.backupPasswordBody, confirmLabel: l10n.backupExport),
    ).show<String>(context);

    if (password == null || !context.mounted) return;
    try {
      await ref.read(dataActionsProvider).exportAndShare(password);
      await AppMotion.success();
      if (context.mounted) AppNotice(message: l10n.backupDone).show(context);
    } catch (error) {
      // Logged with its stack where it failed.
      if (context.mounted) AppNotice(message: l10n.backupFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  static Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Uint8List? bytes;

    try {
      bytes = await BackupFiles.pick();
    } catch (error) {
      // Logged with its stack by BackupFiles.
      if (context.mounted) AppNotice(message: l10n.backupFailed, kind: AppNoticeKind.error).show(context);

      return;
    }
    if (bytes == null || !context.mounted) return;
    final String? password = await AppSheet(
      child: BackupPasswordSheet(title: l10n.restorePasswordTitle, body: l10n.restoreWarning, confirmLabel: l10n.settingsRestore),
    ).show<String>(context);

    if (password == null || !context.mounted) return;
    try {
      final int count = await ref.read(dataActionsProvider).restore(bytes, password);

      await AppMotion.success();
      if (context.mounted) AppNotice(message: l10n.restoreDone(count)).show(context);
    } catch (error) {
      // Logged with its stack by the backup service; here only the message is chosen.
      final String message = switch (error) {
        BackupWrongPassword() => l10n.backupWrongPassword,
        BackupInvalidFile() => l10n.backupInvalid,
        _ => l10n.backupFailed,
      };

      await AppMotion.failure();
      if (context.mounted) AppNotice(message: message, kind: AppNoticeKind.error).show(context);
    }
  }

  static Future<void> _setOsBackup(BuildContext context, WidgetRef ref, bool included) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(osBackupProvider.notifier).set(included);
    } catch (error) {
      // Logged with its stack by OsBackup; the switch stays as it was.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await AppConfirmDialog(
      title: l10n.deleteAllTitle,
      body: l10n.deleteAllBody,
      confirmLabel: l10n.deleteAllConfirm,
      cancelLabel: l10n.commonCancel,
    ).show(context);

    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(dataActionsProvider).deleteAll();
      if (context.mounted) AppNotice(message: l10n.deleteAllDone).show(context);
    } catch (error) {
      // Logged with its stack by DataActions.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.label, required this.route});

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return InkWell(
      onTap: () => context.push(route),
      child: Padding(
        padding: EdgeInsets.only(left: AppSpacing.w16),
        child: Row(
          children: <Widget>[
            AppIcon(icon, color: palette.primary),
            Expanded(child: AppRow(label: label, trailing: AppIcon(AppIcons.chevron, color: palette.muted))),
          ],
        ),
      ),
    );
  }
}

/// Storage card (10): where the data lives, when it was last backed up, then back up / restore.
class _StorageCard extends ConsumerWidget {
  const _StorageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? last = ref.watch(lastBackupProvider);

    return AppCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.w16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: AppSpacing.rowIcon,
                  height: AppSpacing.rowIcon,
                  decoration: BoxDecoration(color: palette.accentSoft, shape: BoxShape.circle),
                  child: Center(child: AppIcon(AppIcons.phone, size: AppIconSize.small, color: palette.primary)),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(l10n.storageLocalTitle, style: AppTypography.bodyStrong(palette)),
                      Text(l10n.settingsStorageBody, style: AppTypography.caption(palette)),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.h12),
            const AppDivider(),
            SizedBox(height: AppSpacing.h12),
            Text(l10n.settingsLastBackup, style: AppTypography.body(palette)),
            Text(
              last == null ? l10n.settingsLastBackupNever : l10n.settingsLastBackupAgo(DateTime.now().difference(last).inDays),
              style: AppTypography.caption(palette),
            ),
            SizedBox(height: AppSpacing.h12),
            Row(
              children: <Widget>[
                Expanded(child: AppButton(label: l10n.settingsBackup, onPressed: () => SettingsScreen._backup(context, ref))),
                SizedBox(width: AppSpacing.actionGap),
                Expanded(child: AppButton(label: l10n.settingsRestore, variant: AppButtonVariant.secondary, onPressed: () => SettingsScreen._restore(context, ref))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
