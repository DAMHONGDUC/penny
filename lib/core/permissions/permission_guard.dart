import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../logging/app_logger.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_style.dart';
import '../theme/app_typography.dart';
import '../widgets/app_bottom_actions.dart';
import '../widgets/app_button.dart';
import '../widgets/app_presenters.dart';
import '../widgets/app_primitives.dart';
import 'permission_gateway.dart';
import 'providers.dart';

/// When to ask for a permission, and what to show once the system will not ask again.
abstract final class PermissionGuard {
  /// After the welcome pages only notifications are asked, once, so reminders work before the first bill.
  /// Location is asked when the tabs first show; camera and photos the first time a feature needs them ([ensure]).
  static Future<void> askAfterOnboarding(PermissionGateway gateway) async {
    const AppPermission permission = AppPermission.notifications;

    if (await gateway.status(permission) == PermissionState.undetermined) await gateway.request(permission);
    AppLogger.info(LogFlow.permissions, 'onboarding/ask', 'permission checked after the welcome pages', <String, Object?>{'permission': permission.name});
  }

  /// For a screen whose plugin asks by itself (the camera of the scanner): only the guide, and only once the system will not ask again.
  static Future<void> guideIfDenied(BuildContext context, WidgetRef ref, AppPermission permission) async {
    final PermissionGateway gateway = ref.read(permissionGatewayProvider);

    if (await gateway.status(permission) != PermissionState.denied || !context.mounted) return;
    await PermissionGuideSheet(permission: permission, onOpenSettings: gateway.openSettings).show(context);
  }

  /// Before a feature that needs [permission]: true when it is on. Never asked asks now; refused before shows
  /// [PermissionGuideSheet], since only Settings can turn it on from there.
  static Future<bool> ensure(BuildContext context, WidgetRef ref, AppPermission permission) async {
    final PermissionGateway gateway = ref.read(permissionGatewayProvider);

    switch (await gateway.status(permission)) {
      case PermissionState.granted:
        return true;
      case PermissionState.undetermined:
        return gateway.request(permission);
      case PermissionState.denied:
        if (context.mounted) await PermissionGuideSheet(permission: permission, onOpenSettings: gateway.openSettings).show(context);

        return false;
    }
  }
}

/// How to turn a refused permission back on: what it is for, the steps in Settings, and a button that opens them.
class PermissionGuideSheet extends StatelessWidget {
  const PermissionGuideSheet({super.key, required this.permission, required this.onOpenSettings});

  final AppPermission permission;
  final Future<void> Function() onOpenSettings;

  Future<void> show(BuildContext context) => AppSheet(child: this).show<void>(context);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (IconData icon, String name, String reason) = switch (permission) {
      AppPermission.notifications => (AppIcons.bell, l10n.permissionNotifications, l10n.permissionNotificationsWhy),
      AppPermission.camera => (AppIcons.camera, l10n.permissionCamera, l10n.permissionCameraWhy),
      AppPermission.photos => (AppIcons.photo, l10n.permissionPhotos, l10n.permissionPhotosWhy),
      AppPermission.location => (AppIcons.place, l10n.permissionLocation, l10n.permissionLocationWhy),
      AppPermission.voice when context.android => (AppIcons.mic, l10n.permissionVoiceAndroid, l10n.permissionVoiceWhyAndroid),
      AppPermission.voice => (AppIcons.mic, l10n.permissionVoice, l10n.permissionVoiceWhy),
    };
    // Android's page lists notifications by themselves, and everything else under Permissions.
    final bool nested = context.android && permission != AppPermission.notifications;
    final List<String> steps = <String>[
      l10n.permissionStepOpen,
      nested ? l10n.permissionStepPickAndroid(name) : l10n.permissionStepPick(name),
      nested ? l10n.permissionStepTurnOnAndroid : l10n.permissionStepTurnOn,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: AppSpacing.rowIcon,
          height: AppSpacing.rowIcon,
          decoration: BoxDecoration(color: palette.accentSoft, shape: BoxShape.circle),
          child: Center(child: AppIcon(icon, color: palette.primary)),
        ),
        SizedBox(height: AppSpacing.h12),
        Text(l10n.permissionTitle(name), style: AppTypography.title(palette)),
        SizedBox(height: AppSpacing.h8),
        Text(reason, style: AppTypography.body(palette).copyWith(color: palette.muted)),
        SizedBox(height: AppSpacing.h16),
        for (final (int index, String step) in steps.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.h8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: AppSpacing.w24,
                  height: AppSpacing.w24,
                  decoration: BoxDecoration(color: palette.chip, shape: BoxShape.circle),
                  child: Center(child: Text('${index + 1}', style: AppTypography.caption(palette).copyWith(color: palette.ink))),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(child: Text(step, style: AppTypography.body(palette))),
              ],
            ),
          ),
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            AppButton(label: l10n.permissionLater, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
            AppButton(
              label: l10n.permissionOpenSettings,
              onPressed: () async {
                Navigator.of(context).pop();
                await onOpenSettings();
              },
            ),
          ],
        ),
      ],
    );
  }
}
