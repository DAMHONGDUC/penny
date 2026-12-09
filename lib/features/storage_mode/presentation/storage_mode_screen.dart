import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/storage_mode.dart';
import '../providers.dart';

/// First launch (screen 01): where the data lives. The router moves on once a mode is saved.
class StorageModeScreen extends ConsumerStatefulWidget {
  const StorageModeScreen({super.key});

  @override
  ConsumerState<StorageModeScreen> createState() => _StorageModeScreenState();
}

class _StorageModeScreenState extends ConsumerState<StorageModeScreen> {
  StorageMode _selected = StorageMode.local;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(height: AppSpacing.h48),
              Text(l10n.appName, style: AppTypography.title(palette).copyWith(color: palette.primary)),
              SizedBox(height: AppSpacing.h16),
              Text(l10n.storageTitle, style: AppTypography.display(palette)),
              SizedBox(height: AppSpacing.h8),
              Text(l10n.storageSubtitle, style: AppTypography.body(palette).copyWith(color: palette.muted)),
              SizedBox(height: AppSpacing.h32),
              _ModeCard(
                icon: AppIcons.phone,
                title: l10n.storageLocalTitle,
                body: l10n.storageLocalBody,
                selected: _selected == StorageMode.local,
                onTap: () => setState(() => _selected = StorageMode.local),
              ),
              SizedBox(height: AppSpacing.h12),
              _ModeCard(icon: AppIcons.cloud, title: l10n.storageCloudTitle, body: l10n.storageCloudBody, selected: false, badge: l10n.storageCloudSoon),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomActions(actions: <Widget>[AppButton(label: l10n.storageContinue, onPressed: _saving ? null : _continue)]),
    );
  }

  Future<void> _continue() async {
    final AppLocalizations l10n = AppLocalizations.of(context);

    setState(() => _saving = true);
    try {
      await ref.read(storageModeProvider.notifier).choose(_selected);
      await AppMotion.success();
    } catch (error) {
      // Already logged with its stack by the controller; the user gets a retry.
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
    if (mounted) setState(() => _saving = false);
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.icon, required this.title, required this.body, required this.selected, this.badge, this.onTap});

  final IconData icon;
  final String title;
  final String body;
  final bool selected;

  /// Shown instead of a selection mark when the option cannot be chosen yet.
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool enabled = onTap != null;

    return Semantics(
      button: enabled,
      selected: selected,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.r24),
            border: Border.all(color: selected ? palette.primary : palette.line, width: selected ? 2 : 1),
          ),
          child: AppCard(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.w20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppIcon(icon, size: AppIconSize.large, color: selected ? palette.primary : palette.ink),
                  SizedBox(width: AppSpacing.w16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: AppTypography.bodyStrong(palette)),
                        SizedBox(height: AppSpacing.h4),
                        Text(body, style: AppTypography.caption(palette)),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.w8),
                  if (badge != null) Text(badge!, style: AppTypography.captionStrong(palette)),
                  if (badge == null && selected) AppIcon(AppIcons.check, color: palette.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
