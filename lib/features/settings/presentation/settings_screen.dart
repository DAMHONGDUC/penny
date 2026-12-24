import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../categories/domain/savings_kinds.dart';
import '../../savings/domain/savings_goal.dart';
import '../../../core/bootstrap/core_providers.dart';
import '../../../core/constants/app_env.dart';
import '../../../core/platform/app_sound.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../ai/providers.dart';
import '../../bills/providers.dart';
import '../../demo/providers.dart';
import '../../qr/providers.dart';
import '../../lock/providers.dart';
import '../providers.dart';
import '../../account/presentation/account_panel.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';

/// Settings (07): storage, security, appearance, delete everything.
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
          AppSectionHeader(l10n.settingsAccount),
          SizedBox(height: AppSpacing.h8),
          const AppCard(child: AccountPanel()),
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
                _LinkRow(icon: AppIcons.bell, label: l10n.logRemindTitle, route: AppRoutes.logReminder),
                const AppDivider(),
                _LinkRow(icon: AppIcons.forCategory(SavingsKinds.savingsKey), label: l10n.savingsHome, route: AppRoutes.savingsOf(SavingsPot.savings.name)),
                const AppDivider(),
                _LinkRow(icon: AppIcons.forCategory(SavingsKinds.stockIcon), label: l10n.investHome, route: AppRoutes.savingsOf(SavingsPot.invest.name)),
                const AppDivider(),
                _LinkRow(icon: AppIcons.creditCard, label: l10n.paymentMethodsTitle, route: AppRoutes.paymentMethods),
                const AppDivider(),
                _LinkRow(icon: AppIcons.paymentMethods, label: l10n.walletsTitle, route: AppRoutes.wallets),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sectionGap),
          AppSectionHeader(l10n.settingsData),
          SizedBox(height: AppSpacing.h8),
          // One card for the data: the bills and export, then the switches.
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (ref.watch(billPhotosProvider)) ...<Widget>[
                  _LinkRow(icon: AppIcons.receipt, label: l10n.billsTitle, route: AppRoutes.bills),
                  const AppDivider(),
                ],
                _LinkRow(icon: AppIcons.exportFor(context), label: l10n.exportTitle, route: AppRoutes.export),
                // Android has no such switch: the app's data is left out of its backups for good (AndroidManifest.xml).
                if (!context.android) ...<Widget>[
                  const AppDivider(),
                  // A tap on the row explains what an iPhone backup keeps; only the switch turns it on.
                  AppRow(
                    label: l10n.settingsOsBackup,
                    onTap: () => AppSheet(child: AppExplainSheet(title: l10n.settingsOsBackup, message: l10n.settingsOsBackupInfo)).show<void>(context),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppInfoButton(title: l10n.settingsOsBackup, message: l10n.settingsOsBackupInfo),
                        AppSwitch(value: ref.watch(osBackupProvider), semanticLabel: l10n.settingsOsBackup, onChanged: (bool on) => _setOsBackup(context, ref, on)),
                      ],
                    ),
                  ),
                ],
                if (ref.watch(aiBackendProvider) != null) ...<Widget>[
                  const AppDivider(),
                  AppRow(
                    label: l10n.settingsAi,
                    onTap: () => AppSheet(child: AppExplainSheet(title: l10n.settingsAi, message: l10n.settingsAiInfo)).show<void>(context),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppInfoButton(title: l10n.settingsAi, message: l10n.settingsAiInfo),
                        AppSwitch(
                          value: ref.watch(aiEnabledProvider),
                          semanticLabel: l10n.settingsAi,
                          onChanged: ref.read(aiEnabledProvider.notifier).set,
                        ),
                      ],
                    ),
                  ),
                ],
                if (ref.watch(crashReportSwitchProvider) != null) ...<Widget>[
                  const AppDivider(),
                  AppRow(
                    label: l10n.settingsCrashReports,
                    onTap: () => AppSheet(child: AppExplainSheet(title: l10n.settingsCrashReports, message: l10n.settingsCrashReportsInfo)).show<void>(context),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppInfoButton(title: l10n.settingsCrashReports, message: l10n.settingsCrashReportsInfo),
                        AppSwitch(value: ref.watch(crashReportsProvider), semanticLabel: l10n.settingsCrashReports, onChanged: (bool on) => _setCrashReports(context, ref, on)),
                      ],
                    ),
                  ),
                ],
                if (ref.watch(billPhotosProvider)) ...<Widget>[
                  const AppDivider(),
                  // As above: the row explains the album in a sheet, the switch turns it on.
                  AppRow(
                    label: l10n.settingsBillAlbum,
                    onTap: () => AppSheet(child: AppExplainSheet(title: l10n.settingsBillAlbum, message: l10n.settingsBillAlbumInfo)).show<void>(context),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppInfoButton(title: l10n.settingsBillAlbum, message: l10n.settingsBillAlbumInfo),
                        AppSwitch(
                          value: ref.watch(billAlbumProvider),
                          semanticLabel: l10n.settingsBillAlbum,
                          onChanged: (bool on) async {
                            // The album needs Photos; refused before, the guide shows and the switch stays off.
                            if (on && !await PermissionGuard.ensure(context, ref, AppPermission.photos)) return;
                            await ref.read(billAlbumProvider.notifier).set(on);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: AppSpacing.sectionGap),
          // Face ID, appearance and language: how Penny opens and looks, in one card.
          AppSectionHeader(l10n.settingsPreferences),
          SizedBox(height: AppSpacing.h8),
          AppCard(
            child: Column(
              children: <Widget>[
                AppRow(
                  label: context.android ? l10n.settingsBiometricAndroid : l10n.settingsBiometric,
                  emphasized: true,
                  trailing: AppSwitch(value: lockEnabled, semanticLabel: context.android ? l10n.settingsBiometricAndroid : l10n.settingsBiometric, onChanged: (bool value) => _setLock(context, ref, value)),
                ),
                const AppDivider(),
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
                const AppDivider(),
                AppOptionRow<NoticeSoundSet>(
                  label: l10n.settingsNoticeSound,
                  options: <AppOption<NoticeSoundSet>>[
                    AppOption<NoticeSoundSet>(NoticeSoundSet.air, l10n.noticeSoundAir),
                    AppOption<NoticeSoundSet>(NoticeSoundSet.drop, l10n.noticeSoundDrop),
                    AppOption<NoticeSoundSet>(NoticeSoundSet.chime, l10n.noticeSoundChime),
                    AppOption<NoticeSoundSet>(NoticeSoundSet.off, l10n.noticeSoundOff),
                  ],
                  selected: ref.watch(noticeSoundProvider),
                  onChanged: (NoticeSoundSet set) => ref.read(noticeSoundProvider.notifier).select(set),
                ),
              ],
            ),
          ),
          // Developer aids: only in a debug build.
          if (kDebugMode) ...<Widget>[
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(l10n.settingsDeveloper),
            SizedBox(height: AppSpacing.h8),
            AppCard(
              child: Column(
                children: <Widget>[
                  AppRow(
                    label: l10n.settingsDemo,
                    subtitle: l10n.settingsDemoBody,
                    trailing: AppSwitch(value: ref.watch(demoDataProvider), semanticLabel: l10n.settingsDemo, onChanged: (bool on) => _setDemo(context, ref, on)),
                  ),
                  const AppDivider(),
                  AppRow(
                    label: l10n.settingsMockScan,
                    subtitle: l10n.settingsMockScanBody,
                    trailing: AppSwitch(
                      value: ref.watch(mockScanProvider),
                      semanticLabel: l10n.settingsMockScan,
                      onChanged: (bool on) => ref.read(mockScanProvider.notifier).set(on),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: AppSpacing.h24),
          Center(
              child: TextButton(
                onPressed: () => _deleteAll(context, ref),
                child: Text(l10n.settingsDeleteAll, style: AppTypography.caption(palette).copyWith(color: palette.danger)),
              ),
            ),
          // Says which build is on the phone when a bug is reported: version, build number, environment.
          if (ref.watch(packageInfoProvider).value case final PackageInfo info)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.h12),
              child: Text(
                l10n.settingsVersion(appVersionLabel(info)),
                textAlign: TextAlign.center,
                style: AppTypography.caption(palette).copyWith(color: palette.muted),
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

  static Future<void> _setOsBackup(BuildContext context, WidgetRef ref, bool included) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(osBackupProvider.notifier).set(included);
    } catch (error) {
      // Logged with its stack by OsBackup; the switch stays as it was.
      if (context.mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  static Future<void> _setCrashReports(BuildContext context, WidgetRef ref, bool enabled) async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    try {
      await ref.read(crashReportsProvider.notifier).set(enabled);
    } catch (error) {
      // Logged with its stack by the controller; the switch stays as it was.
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
